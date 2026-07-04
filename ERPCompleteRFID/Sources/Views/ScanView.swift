import SwiftUI

struct ScanView: View {
    @EnvironmentObject private var auth: AuthStore
    @EnvironmentObject private var reader: RfidReaderService
    @State private var manualEpc = ""
    @State private var resolveResult: TagResolveData?
    @State private var errorMessage: String?
    @State private var loading = false

    var body: some View {
        NavigationStack {
            List {
                Section("Reader") {
                    HStack {
                        Circle()
                            .fill(reader.isConnected ? Color.green : Color.orange)
                            .frame(width: 10, height: 10)
                        Text(reader.statusMessage)
                    }
                    Button("Connect reader") { reader.connect() }
                    Button("Disconnect", role: .destructive) { reader.disconnect() }
                }
                Section("Tag") {
                    TextField("EPC (manual test)", text: $manualEpc)
                        .textInputAutocapitalization(.never)
                    Button("Resolve on server") {
                        Task { await resolve(epc: manualEpc) }
                    }
                    .disabled(manualEpc.isEmpty || loading)
                    if let epc = reader.lastEpc {
                        Text("Last scan: \(epc)").font(.caption)
                    }
                }
                if loading {
                    Section { ProgressView("Resolving…") }
                }
                if let resolveResult {
                    Section("Product") {
                        if let name = resolveResult.productName {
                            LabeledContent("Name", value: name)
                        }
                        if let sku = resolveResult.sku {
                            LabeledContent("SKU", value: sku)
                        }
                        if resolveResult.resolved != true && resolveResult.productName == nil && resolveResult.sku == nil {
                            Text("No product linked to this EPC")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                if let errorMessage {
                    Section {
                        Text(errorMessage).foregroundStyle(.red).font(.footnote)
                    }
                }
            }
            .navigationTitle("Scan")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if let user = auth.user {
                        Text(user.name).font(.caption)
                    }
                }
            }
        }
    }

    private func resolve(epc: String) async {
        guard let token = auth.token else { return }
        loading = true
        errorMessage = nil
        resolveResult = nil
        defer { loading = false }
        do {
            resolveResult = try await ErpApiClient.shared.resolveTag(epc: epc.trimmingCharacters(in: .whitespacesAndNewlines), token: token)
            reader.simulateScan(epc)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

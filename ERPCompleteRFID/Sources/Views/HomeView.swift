import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var auth: AuthStore
    @EnvironmentObject private var reader: RfidReaderService
    let onChangeWorkspace: () -> Void

    var body: some View {
        ErpScaffold(title: "Home", subtitle: auth.warehouseName ?? auth.businessUnitName) {
            ReaderStatusCard()

            ErpCard {
                Text("Workspace").font(.caption.weight(.semibold)).foregroundStyle(AppColors.slateMuted)
                Text(auth.warehouseName ?? "—").font(.headline)
                Text("\(auth.businessUnitName ?? "") · \(auth.teamName ?? "")")
                    .font(.caption)
                    .foregroundStyle(AppColors.slateMuted)
                Button("Change workspace") { onChangeWorkspace() }
                    .font(.subheadline)
            }

            ErpCard {
                Text("Quick actions").font(.caption.weight(.semibold)).foregroundStyle(AppColors.slateMuted)
                ErpPrimaryButton(title: reader.isConnected ? "Reader connected" : "Connect reader") {
                    reader.connect()
                }
            }
        }
    }
}

struct ConnectView: View {
    @EnvironmentObject private var reader: RfidReaderService

    var body: some View {
        ErpScaffold(title: "Connect", subtitle: "Pair Zebra RFID reader") {
            ReaderStatusCard()
            ErpCard {
                Text("Bluetooth pairing and Zebra SDK integration run on device build (Mac + Xcode).")
                    .font(.subheadline)
                    .foregroundStyle(AppColors.slateMuted)
                ErpPrimaryButton(title: "Connect reader") { reader.connect() }
                Button("Disconnect", role: .destructive) { reader.disconnect() }
            }
        }
    }
}

struct OperationsView: View {
    let onOpen: (AppRoute) -> Void

    var body: some View {
        ErpScaffold(title: "Operations", subtitle: "Warehouse workflows") {
            ForEach(WorkflowTileModel.operations) { tile in
                WorkflowTile(tile: tile) { onOpen(tile.route) }
            }
        }
    }
}

struct SearchView: View {
    @EnvironmentObject private var auth: AuthStore
    @EnvironmentObject private var reader: RfidReaderService
    @State private var epc = ""
    @State private var result: TagResolveData?
    @State private var errorMessage: String?
    @State private var loading = false

    var body: some View {
        ErpScaffold(title: "Search", subtitle: "Resolve EPC on server") {
            TextField("EPC", text: $epc)
                .textInputAutocapitalization(.never)
                .padding(12)
                .background(AppColors.slateSurface)
                .clipShape(RoundedRectangle(cornerRadius: 10))

            ErpPrimaryButton(title: "Resolve", loading: loading) {
                Task { await resolve() }
            }
            .disabled(epc.isEmpty)

            if let result {
                ErpCard {
                    if let name = result.productName { LabeledContent("Product", value: name) }
                    if let sku = result.sku { LabeledContent("SKU", value: sku) }
                    if result.resolved != true && result.productName == nil {
                        Text("Tag not registered").foregroundStyle(AppColors.slateMuted)
                    }
                }
            }
            if let errorMessage {
                Text(errorMessage).foregroundStyle(AppColors.errorRed).font(.footnote)
            }
        }
    }

    private func resolve() async {
        guard let token = auth.token else { return }
        loading = true
        errorMessage = nil
        result = nil
        defer { loading = false }
        do {
            result = try await ErpApiClient.shared.resolveTag(epc: epc.trimmingCharacters(in: .whitespacesAndNewlines), token: token)
            reader.simulateScan(epc)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct WorkflowPlaceholderView: View {
    let route: AppRoute
    let onBack: () -> Void

    var body: some View {
        ErpScaffold(title: route.tabLabel, onBack: onBack) {
            ErpCard {
                Text("This workflow mirrors Android \(route.rawValue) — implement with same API calls as ErpApiService.kt.")
                    .foregroundStyle(AppColors.slateMuted)
                Text("Zebra tag events will feed resolve/confirm endpoints once SDK is linked on Mac.")
                    .font(.caption)
                    .foregroundStyle(AppColors.slateMuted)
            }
        }
    }
}

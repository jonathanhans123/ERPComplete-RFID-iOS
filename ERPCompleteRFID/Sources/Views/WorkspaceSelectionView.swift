import SwiftUI

struct WorkspaceSelectionView: View {
    @EnvironmentObject private var auth: AuthStore
    @State private var workspaces: [WorkspaceOption] = []
    @State private var loading = true
    @State private var errorMessage: String?

    var body: some View {
        ErpScaffold(title: "Select workspace", subtitle: auth.user?.name) {
            if loading {
                ProgressView("Loading warehouses…")
            } else if let errorMessage {
                Text(errorMessage).foregroundStyle(AppColors.errorRed)
                Button("Retry") { Task { await load() } }
            } else if workspaces.isEmpty {
                Text("No warehouses available for your account.")
                    .foregroundStyle(AppColors.slateMuted)
            } else {
                ForEach(workspaces) { ws in
                    Button {
                        auth.saveWorkspace(ws)
                    } label: {
                        ErpCard {
                            HStack {
                                Image(systemName: "building.2.fill").foregroundStyle(AppColors.indigoPrimary)
                                VStack(alignment: .leading) {
                                    Text(ws.warehouseName).font(.headline)
                                    Text("\(ws.businessUnitName) · Team \(ws.teamName ?? "#\(ws.teamId)")")
                                        .font(.caption)
                                        .foregroundStyle(AppColors.slateMuted)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }

            Button("Sign out", role: .destructive) { auth.logout() }
                .padding(.top, 8)
        }
        .task { await load() }
    }

    private func load() async {
        guard let token = auth.token else { return }
        loading = true
        errorMessage = nil
        defer { loading = false }
        do {
            let payload = try await ErpApiClient.shared.workspaces(token: token)
            workspaces = payload.workspaces ?? []
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var auth: AuthStore
    @State private var apiUrl = APIConfig.baseURL.absoluteString

    var body: some View {
        ErpScaffold(title: "Settings", subtitle: auth.user?.email) {
            if let user = auth.user {
                ErpCard {
                    LabeledContent("Name", value: user.name)
                    LabeledContent("Email", value: user.email)
                }
            }

            ErpCard {
                Text("API server").font(.caption.weight(.semibold)).foregroundStyle(AppColors.slateMuted)
                TextField("Base URL", text: $apiUrl)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.URL)
                Button("Save URL") { APIConfig.saveBaseURL(apiUrl) }
            }

            ErpCard {
                LabeledContent("Business unit", value: auth.businessUnitName ?? "—")
                LabeledContent("Warehouse", value: auth.warehouseName ?? "—")
                LabeledContent("Team", value: auth.teamName ?? "—")
            }

            Button("Sign out", role: .destructive) { auth.logout() }
        }
    }
}

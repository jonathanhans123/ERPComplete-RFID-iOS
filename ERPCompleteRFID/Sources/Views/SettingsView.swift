import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var auth: AuthStore
    @State private var apiUrl = APIConfig.baseURL.absoluteString

    var body: some View {
        NavigationStack {
            Form {
                if let user = auth.user {
                    Section("Signed in as") {
                        Text(user.name)
                        Text(user.email).foregroundStyle(.secondary)
                    }
                }
                Section("API") {
                    TextField("Base URL", text: $apiUrl)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.URL)
                    Button("Save URL") {
                        APIConfig.saveBaseURL(apiUrl)
                    }
                }
                Section {
                    Button("Sign out", role: .destructive) {
                        auth.logout()
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}

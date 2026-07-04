import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var auth: AuthStore
    @State private var email = ""
    @State private var password = ""
    @State private var apiUrl = APIConfig.baseURL.absoluteString
    @State private var loading = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Server") {
                    TextField("API base URL", text: $apiUrl)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                }
                Section("Account") {
                    TextField("Email", text: $email)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.emailAddress)
                    SecureField("Password", text: $password)
                }
                if let errorMessage {
                    Section {
                        Text(errorMessage).foregroundStyle(.red).font(.footnote)
                    }
                }
                Section {
                    Button {
                        Task { await signIn() }
                    } label: {
                        HStack {
                            Spacer()
                            if loading { ProgressView() }
                            Text(loading ? "Signing in…" : "Sign in")
                            Spacer()
                        }
                    }
                    .disabled(loading || email.isEmpty || password.isEmpty)
                }
            }
            .navigationTitle("ERPComplete RFID")
        }
    }

    private func signIn() async {
        loading = true
        errorMessage = nil
        APIConfig.saveBaseURL(apiUrl)
        defer { loading = false }
        do {
            let response = try await ErpApiClient.shared.login(email: email, password: password)
            auth.applyLogin(response)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

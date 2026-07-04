import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var auth: AuthStore
    @State private var email = ""
    @State private var password = ""
    @State private var apiUrl = APIConfig.baseURL.absoluteString
    @State private var passwordVisible = false
    @State private var loading = false
    @State private var errorMessage: String?

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ErpGradientHeader(title: "ERPComplete RFID", subtitle: "Zebra handheld companion")
                    .padding(.horizontal, 20)
                    .padding(.top, 32)

                VStack(alignment: .leading, spacing: 16) {
                    Text("Welcome back")
                        .font(.title3.bold())
                    Text("Sign in with your ERP user — same account as the web app.")
                        .font(.subheadline)
                        .foregroundStyle(AppColors.slateMuted)

                    TextField("API base URL", text: $apiUrl)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                        .padding(12)
                        .background(AppColors.slateSurface)
                        .clipShape(RoundedRectangle(cornerRadius: 10))

                    TextField("Email", text: $email)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.emailAddress)
                        .padding(12)
                        .background(AppColors.slateSurface)
                        .clipShape(RoundedRectangle(cornerRadius: 10))

                    HStack {
                        Group {
                            if passwordVisible {
                                TextField("Password", text: $password)
                            } else {
                                SecureField("Password", text: $password)
                            }
                        }
                        .textInputAutocapitalization(.never)
                        Button { passwordVisible.toggle() } label: {
                            Image(systemName: passwordVisible ? "eye.slash" : "eye")
                                .foregroundStyle(AppColors.slateMuted)
                        }
                    }
                    .padding(12)
                    .background(AppColors.slateSurface)
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                    if let errorMessage {
                        Text(errorMessage).font(.footnote).foregroundStyle(AppColors.errorRed)
                    }

                    ErpPrimaryButton(title: "Sign in", loading: loading) {
                        Task { await signIn() }
                    }
                    .disabled(email.isEmpty || password.isEmpty)

                    Text("API: \(APIConfig.baseURL.absoluteString)")
                        .font(.caption2)
                        .foregroundStyle(AppColors.slateMuted)
                }
                .padding(24)
            }
        }
        .background(AppColors.slateBackground)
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

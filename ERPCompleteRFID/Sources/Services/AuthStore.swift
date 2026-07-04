import Foundation
import Security

@MainActor
final class AuthStore: ObservableObject {
    static let shared = AuthStore()

    @Published private(set) var token: String?
    @Published private(set) var user: UserSummary?

    private let tokenKey = "erp.rfid.bearerToken"
    private let userKey = "erp.rfid.userJson"

    init() {
        token = KeychainHelper.load(key: tokenKey)
        if let data = UserDefaults.standard.data(forKey: userKey),
           let decoded = try? JSONDecoder().decode(UserSummary.self, from: data) {
            user = decoded
        }
    }

    var isAuthenticated: Bool { token != nil && !(token?.isEmpty ?? true) }

    func applyLogin(_ response: LoginResponse) {
        guard let t = response.bearerToken else { return }
        token = t
        user = response.user
        KeychainHelper.save(key: tokenKey, value: t)
        if let user, let data = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(data, forKey: userKey)
        }
    }

    func logout() {
        token = nil
        user = nil
        KeychainHelper.delete(key: tokenKey)
        UserDefaults.standard.removeObject(forKey: userKey)
    }
}

enum KeychainHelper {
    static func save(key: String, value: String) {
        let data = Data(value.utf8)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }

    static func load(key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var item: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess,
              let data = item as? Data,
              let str = String(data: data, encoding: .utf8) else { return nil }
        return str
    }

    static func delete(key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]
        SecItemDelete(query as CFDictionary)
    }
}

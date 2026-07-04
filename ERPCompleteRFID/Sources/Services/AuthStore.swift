import Foundation
import Security

@MainActor
final class AuthStore: ObservableObject {
    static let shared = AuthStore()

    @Published private(set) var token: String?
    @Published private(set) var user: UserSummary?
    @Published private(set) var businessUnitId: String?
    @Published private(set) var businessUnitName: String?
    @Published private(set) var teamId: String?
    @Published private(set) var teamName: String?
    @Published private(set) var warehouseId: String?
    @Published private(set) var warehouseName: String?

    private let tokenKey = "erp.rfid.bearerToken"
    private let userKey = "erp.rfid.userJson"
    private let buKey = "erp.rfid.bu"
    private let buNameKey = "erp.rfid.buName"
    private let teamKey = "erp.rfid.team"
    private let teamNameKey = "erp.rfid.teamName"
    private let whKey = "erp.rfid.warehouse"
    private let whNameKey = "erp.rfid.warehouseName"

    init() {
        token = KeychainHelper.load(key: tokenKey)
        if let data = UserDefaults.standard.data(forKey: userKey),
           let decoded = try? JSONDecoder().decode(UserSummary.self, from: data) {
            user = decoded
        }
        businessUnitId = UserDefaults.standard.string(forKey: buKey)
        businessUnitName = UserDefaults.standard.string(forKey: buNameKey)
        teamId = UserDefaults.standard.string(forKey: teamKey)
        teamName = UserDefaults.standard.string(forKey: teamNameKey)
        warehouseId = UserDefaults.standard.string(forKey: whKey)
        warehouseName = UserDefaults.standard.string(forKey: whNameKey)
    }

    var isAuthenticated: Bool { token != nil && !(token?.isEmpty ?? true) }
    var hasWorkspace: Bool {
        !(businessUnitId?.isEmpty ?? true) && !(teamId?.isEmpty ?? true) && !(warehouseId?.isEmpty ?? true)
    }

    func applyLogin(_ response: LoginResponse) {
        guard let t = response.bearerToken else { return }
        token = t
        user = response.user
        KeychainHelper.save(key: tokenKey, value: t)
        if let user, let data = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(data, forKey: userKey)
        }
        clearWorkspace()
    }

    func saveWorkspace(_ option: WorkspaceOption) {
        businessUnitId = String(option.businessUnitId)
        businessUnitName = option.businessUnitName
        warehouseId = String(option.warehouseId)
        warehouseName = option.warehouseName
        teamId = String(option.teamId)
        teamName = option.teamName
        UserDefaults.standard.set(businessUnitId, forKey: buKey)
        UserDefaults.standard.set(businessUnitName, forKey: buNameKey)
        UserDefaults.standard.set(teamId, forKey: teamKey)
        UserDefaults.standard.set(teamName, forKey: teamNameKey)
        UserDefaults.standard.set(warehouseId, forKey: whKey)
        UserDefaults.standard.set(warehouseName, forKey: whNameKey)
    }

    func clearWorkspace() {
        businessUnitId = nil
        businessUnitName = nil
        teamId = nil
        teamName = nil
        warehouseId = nil
        warehouseName = nil
        [buKey, buNameKey, teamKey, teamNameKey, whKey, whNameKey].forEach { UserDefaults.standard.removeObject(forKey: $0) }
    }

    func logout() {
        token = nil
        user = nil
        clearWorkspace()
        KeychainHelper.delete(key: tokenKey)
        UserDefaults.standard.removeObject(forKey: userKey)
    }
}

enum KeychainHelper {
    static func save(key: String, value: String) {
        let data = Data(value.utf8)
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrAccount as String: key, kSecValueData as String: data]
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }

    static func load(key: String) -> String? {
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrAccount as String: key, kSecReturnData as String: true, kSecMatchLimit as String: kSecMatchLimitOne]
        var item: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess,
              let data = item as? Data,
              let str = String(data: data, encoding: .utf8) else { return nil }
        return str
    }

    static func delete(key: String) {
        SecItemDelete([kSecClass as String: kSecClassGenericPassword, kSecAttrAccount as String: key] as CFDictionary)
    }
}

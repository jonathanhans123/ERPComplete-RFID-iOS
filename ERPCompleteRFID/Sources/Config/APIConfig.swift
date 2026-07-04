import Foundation

enum APIConfig {
    /// Production VPS — override in Settings or UserDefaults key `apiBaseUrl`.
    static let defaultBaseURL = URL(string: "https://srv1804550.hstgr.cloud/api/v1")!

    static var baseURL: URL {
        if let saved = UserDefaults.standard.string(forKey: "apiBaseUrl"),
           let url = URL(string: saved.trimmingCharacters(in: .whitespacesAndNewlines)),
           !saved.isEmpty {
            return url
        }
        return defaultBaseURL
    }

    static func saveBaseURL(_ string: String) {
        UserDefaults.standard.set(string.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "apiBaseUrl")
    }
}

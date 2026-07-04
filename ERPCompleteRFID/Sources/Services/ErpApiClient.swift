import Foundation

enum APIError: LocalizedError {
    case invalidURL
    case unauthorized
    case server(Int, String?)
    case decoding(Error)
    case network(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid API URL"
        case .unauthorized: return "Session expired. Sign in again."
        case .server(let code, let msg): return msg ?? "Server error (\(code))"
        case .decoding: return "Unexpected response from server"
        case .network(let err): return err.localizedDescription
        }
    }
}

final class ErpApiClient {
    static let shared = ErpApiClient()
    private let session = URLSession.shared

    private func request<T: Decodable>(
        _ path: String,
        method: String = "GET",
        body: Encodable? = nil,
        token: String? = nil
    ) async throws -> T {
        let base = APIConfig.baseURL
        guard let url = URL(string: path, relativeTo: base)?.absoluteURL else {
            throw APIError.invalidURL
        }
        var req = URLRequest(url: url)
        req.httpMethod = method
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token, !token.isEmpty {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        if let body {
            req.httpBody = try JSONEncoder().encode(AnyEncodable(body))
        }

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: req)
        } catch {
            throw APIError.network(error)
        }

        guard let http = response as? HTTPURLResponse else {
            throw APIError.server(-1, nil)
        }
        if http.statusCode == 401 { throw APIError.unauthorized }
        guard (200..<300).contains(http.statusCode) else {
            let msg = String(data: data, encoding: .utf8)
            throw APIError.server(http.statusCode, msg)
        }
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw APIError.decoding(error)
        }
    }

    func login(email: String, password: String) async throws -> LoginResponse {
        let payload = LoginRequest(
            email: email,
            password: password,
            deviceName: UIDeviceName.current
        )
        return try await request("auth/login", method: "POST", body: payload)
    }

    func workspaces(token: String) async throws -> [WorkspaceSummary] {
        struct Wrap: Decodable { let data: [WorkspaceSummary]?; let workspaces: [WorkspaceSummary]? }
        let w: Wrap = try await request("auth/workspaces", token: token)
        return w.data ?? w.workspaces ?? []
    }

    func resolveTag(epc: String, token: String) async throws -> TagResolveData {
        let envelope: ApiEnvelope<TagResolveData> = try await request(
            "rfid/resolve",
            method: "POST",
            body: TagResolveRequest(epc: epc),
            token: token
        )
        return envelope.data ?? TagResolveData(epc: epc, resolved: false, info: nil)
    }
}

private struct AnyEncodable: Encodable {
    private let encode: (Encoder) throws -> Void
    init(_ wrapped: Encodable) {
        encode = wrapped.encode
    }
    func encode(to encoder: Encoder) throws { try encode(encoder) }
}

enum UIDeviceName {
    static var current: String {
        #if os(iOS)
        return "ERPComplete-RFID-iOS"
        #else
        return "ERPComplete-RFID-iOS-Simulator"
        #endif
    }
}

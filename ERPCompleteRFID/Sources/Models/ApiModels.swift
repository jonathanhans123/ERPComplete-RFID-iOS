import Foundation

struct LoginRequest: Encodable {
    let email: String
    let password: String
    let deviceName: String

    enum CodingKeys: String, CodingKey {
        case email, password
        case deviceName = "device_name"
    }
}

struct LoginResponse: Decodable {
    let token: String?
    let accessToken: String?
    let user: UserSummary?

    enum CodingKeys: String, CodingKey {
        case token
        case accessToken = "access_token"
        case user
    }

    var bearerToken: String? { token ?? accessToken }
}

struct UserSummary: Decodable, Identifiable {
    let id: Int
    let name: String
    let email: String
}

struct WorkspaceOption: Decodable, Identifiable {
    var id: String { "\(businessUnitId)-\(warehouseId)" }
    let businessUnitId: Int
    let businessUnitName: String
    let warehouseId: Int
    let warehouseName: String
    let teamId: Int
    let teamName: String?

    enum CodingKeys: String, CodingKey {
        case businessUnitId = "business_unit_id"
        case businessUnitName = "business_unit_name"
        case warehouseId = "warehouse_id"
        case warehouseName = "warehouse_name"
        case teamId = "team_id"
        case teamName = "team_name"
    }
}

struct WorkspacesPayload: Decodable {
    let workspaces: [WorkspaceOption]?
    let businessUnits: [BusinessUnitSummary]?

    enum CodingKeys: String, CodingKey {
        case workspaces
        case businessUnits = "business_units"
    }
}

struct BusinessUnitSummary: Decodable, Identifiable {
    let id: Int
    let name: String
}

struct TagResolveRequest: Encodable {
    let epc: String
}

struct ApiEnvelope<T: Decodable>: Decodable {
    let success: Bool?
    let message: String?
    let data: T?
}

struct TagResolveData: Decodable {
    let epc: String?
    let resolved: Bool?
    let info: [String: AnyDecodable]?

    var productName: String? {
        info?["product_name"]?.stringValue ?? info?["name"]?.stringValue
    }

    var sku: String? { info?["sku"]?.stringValue }
}

/// Loose JSON value for RFID resolve `info` map.
struct AnyDecodable: Decodable {
    let stringValue: String?

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let s = try? container.decode(String.self) {
            stringValue = s
        } else if let i = try? container.decode(Int.self) {
            stringValue = String(i)
        } else if let d = try? container.decode(Double.self) {
            stringValue = String(d)
        } else {
            stringValue = nil
        }
    }
}

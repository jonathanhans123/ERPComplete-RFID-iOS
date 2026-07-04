import Foundation

/// Mirror of Android ui/navigation/Routes.kt
enum AppRoute: String, Hashable {
    case login
    case workspace
    case main
    case home
    case connect
    case operations
    case search
    case settings
    case receive
    case putaway
    case pick
    case cycleCount
    case rfidSession
    case encode
    case locate
    case inventory

    static let bottomTabs: [AppRoute] = [.home, .connect, .operations, .search, .settings]

    var tabLabel: String {
        switch self {
        case .home: return "Home"
        case .connect: return "Connect"
        case .operations: return "Operations"
        case .search: return "Search"
        case .settings: return "Settings"
        default: return rawValue.capitalized
        }
    }

    var tabIcon: String {
        switch self {
        case .home: return "house.fill"
        case .connect: return "antenna.radiowaves.left.and.right"
        case .operations: return "shippingbox.fill"
        case .search: return "magnifyingglass"
        case .settings: return "gearshape.fill"
        default: return "circle"
        }
    }
}

struct WorkflowTileModel: Identifiable {
    let id = UUID()
    let route: AppRoute
    let title: String
    let subtitle: String
    let icon: String
}

extension WorkflowTileModel {
    static let operations: [WorkflowTileModel] = [
        .init(route: .receive, title: "Goods Receipt", subtitle: "Receive and RFID-scan inbound stock", icon: "truck.box.fill"),
        .init(route: .putaway, title: "Putaway", subtitle: "Confirm putaway tasks with RFID", icon: "arrow.down.to.line"),
        .init(route: .pick, title: "Pick List", subtitle: "Pick confirm with handheld reader", icon: "cart.fill"),
        .init(route: .cycleCount, title: "Cycle Count", subtitle: "Stock opname / cycle count session", icon: "list.clipboard.fill"),
        .init(route: .rfidSession, title: "RFID Session", subtitle: "Bulk tag read session", icon: "dot.radiowaves.left.and.right"),
        .init(route: .encode, title: "Encode", subtitle: "Write EPC tags for products", icon: "qrcode"),
        .init(route: .locate, title: "Locate", subtitle: "Find tag by proximity", icon: "location.fill"),
        .init(route: .inventory, title: "Inventory", subtitle: "Adjust stock at location", icon: "building.2.fill"),
    ]
}

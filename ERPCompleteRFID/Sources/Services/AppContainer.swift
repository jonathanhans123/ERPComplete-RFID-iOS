import Foundation

@MainActor
final class AppContainer: ObservableObject {
    static let shared = AppContainer()

    let auth = AuthStore.shared
    let reader = RfidReaderService.shared
    let api = ErpApiClient.shared
}

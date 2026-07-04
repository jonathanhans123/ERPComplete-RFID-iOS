import SwiftUI

@main
struct ERPCompleteRFIDApp: App {
    @StateObject private var auth = AuthStore.shared
    @StateObject private var reader = RfidReaderService.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(auth)
                .environmentObject(reader)
        }
    }
}

struct RootView: View {
    @EnvironmentObject private var auth: AuthStore

    var body: some View {
        Group {
            if auth.isAuthenticated {
                MainTabView()
            } else {
                LoginView()
            }
        }
    }
}

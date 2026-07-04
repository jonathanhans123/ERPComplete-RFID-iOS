import SwiftUI

@main
struct ERPCompleteRFIDApp: App {
    @StateObject private var container = AppContainer.shared

    var body: some Scene {
        WindowGroup {
            RootNavigationView()
                .environmentObject(container.auth)
                .environmentObject(container.reader)
        }
    }
}

struct RootNavigationView: View {
    @EnvironmentObject private var auth: AuthStore

    var body: some View {
        Group {
            if !auth.isAuthenticated {
                LoginView()
            } else if !auth.hasWorkspace {
                WorkspaceSelectionView()
            } else {
                MainShellView()
            }
        }
        .animation(.easeInOut(duration: 0.2), value: auth.isAuthenticated)
        .animation(.easeInOut(duration: 0.2), value: auth.hasWorkspace)
    }
}

import SwiftUI

struct MainShellView: View {
    @State private var tab: AppRoute = .home
    @State private var workflowRoute: AppRoute?

    var body: some View {
        VStack(spacing: 0) {
            Group {
                if let workflowRoute {
                    WorkflowPlaceholderView(route: workflowRoute) { self.workflowRoute = nil }
                } else {
                    switch tab {
                    case .home: HomeView(onChangeWorkspace: { AuthStore.shared.clearWorkspace() })
                    case .connect: ConnectView()
                    case .operations: OperationsView { workflowRoute = $0 }
                    case .search: SearchView()
                    case .settings: SettingsView()
                    default: HomeView(onChangeWorkspace: { AuthStore.shared.clearWorkspace() })
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            if workflowRoute == nil {
                ErpBottomBar(selected: tab) { tab = $0 }
            }
        }
        .background(AppColors.slateBackground)
    }
}

struct ErpBottomBar: View {
    let selected: AppRoute
    let onSelect: (AppRoute) -> Void

    var body: some View {
        HStack {
            ForEach(AppRoute.bottomTabs, id: \.self) { route in
                Button { onSelect(route) } label: {
                    VStack(spacing: 4) {
                        Image(systemName: route.tabIcon)
                            .font(.system(size: route == .operations ? 22 : 18))
                        Text(route.tabLabel).font(.caption2)
                    }
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(selected == route ? AppColors.indigoPrimary : AppColors.slateMuted)
                    .padding(.vertical, 8)
                }
                .buttonStyle(.plain)
            }
        }
        .background(AppColors.slateSurface)
        .overlay(Rectangle().frame(height: 1).foregroundStyle(Color.black.opacity(0.06)), alignment: .top)
    }
}

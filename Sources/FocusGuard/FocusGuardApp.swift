import SwiftUI

@main
struct FocusGuardApp: App {
    @State private var store = FocusGuardStore()

    var body: some Scene {
        WindowGroup {
            DashboardView()
                .environment(store)
                .frame(minWidth: 980, minHeight: 680)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1180, height: 800)
    }
}

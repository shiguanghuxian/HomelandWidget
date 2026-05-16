import SwiftUI

@main
struct HomelandWidgetApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
#if os(macOS)
        .windowResizability(.contentSize)
#endif
    }
}


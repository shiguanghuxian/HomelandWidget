import SwiftUI

@main
struct HomelandWidgetApp: App {
    var body: some Scene {
#if os(macOS)
        WindowGroup {
            RootView()
        }
        .windowResizability(.contentSize)
        .commands {
            HomelandHelpCommands()
        }

        Window("山河屏帮助", id: HomelandWindowID.help) {
            HelpView()
        }
        .defaultSize(width: 620, height: 680)
        .windowResizability(.contentSize)
#else
        WindowGroup {
            RootView()
        }
#endif
    }
}

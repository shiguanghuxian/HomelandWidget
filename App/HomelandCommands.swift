import SwiftUI

#if os(macOS)
enum HomelandWindowID {
    static let help = "homeland-help"
}

struct HomelandHelpCommands: Commands {
    @Environment(\.openWindow) private var openWindow

    var body: some Commands {
        CommandGroup(replacing: .help) {
            Button("山河屏帮助") {
                openWindow(id: HomelandWindowID.help)
            }
            .keyboardShortcut("?", modifiers: .command)
        }
    }
}
#endif

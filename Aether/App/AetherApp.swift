import AetherCore
import SwiftUI

@main
struct AetherApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        // The real Settings window arrives in M5.
        Settings {
            Text("Settings are coming in M5.")
                .padding(40)
        }
        .commands {
            AetherCommands(appDelegate: appDelegate)
        }
    }
}

/// In-app shortcuts. Holds AppDelegate so panel is accessed lazily inside actions,
/// not during scene construction (which would crash before the SwiftUI environment is ready).
struct AetherCommands: Commands {
    let appDelegate: AppDelegate

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("New Chat") { 
                appDelegate.chat.newChat()
                appDelegate.panel.show()
            }
            .keyboardShortcut("n")

            Button("New Private Chat") {
                appDelegate.chat.newChat(isPrivate: true)
                appDelegate.panel.show()
            }
            .keyboardShortcut("n", modifiers: [.command, .shift])
        }

        CommandMenu("Chat") {
            Button("Claude") { appDelegate.chat.switchProvider(to: .claude) }
                .keyboardShortcut("1")
            Button("ChatGPT") { appDelegate.chat.switchProvider(to: .chatgpt) }
                .keyboardShortcut("2")
            Divider()
            Button("Stop Reply") { appDelegate.chat.stop() }
                .keyboardShortcut(".")
            Button("Hide Aether") { appDelegate.panel.hide() }
                .keyboardShortcut("w")
        }
    }
}

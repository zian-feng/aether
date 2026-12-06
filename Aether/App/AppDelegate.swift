import AppKit
import KeyboardShortcuts

/// Starts each part of the app, in order.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let chat = ChatController()
    lazy var panel = PanelController(chat: chat)
    private lazy var statusItem = StatusItemController(panel: panel, chat: chat)

    func applicationDidFinishLaunching(_: Notification) {
        NSApp.setActivationPolicy(.accessory) // menu bar only, no Dock icon
        statusItem.start()
        KeyboardShortcuts.onKeyUp(for: .togglePanel) { [weak self] in
            self?.panel.toggle()
        }
        panel.show()
    }
}

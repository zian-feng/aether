import AetherCore
import AppKit

/// The menu bar icon: left-click shows or hides Aether, right-click opens the menu.
@MainActor
final class StatusItemController: NSObject {
    private let panel: PanelController
    private let chat: ChatController
    private var statusItem: NSStatusItem?

    init(panel: PanelController, chat: ChatController) {
        self.panel = panel
        self.chat = chat
    }

    func start() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = item.button {
            button.image = NSImage(
                systemSymbolName: "bubble.left.and.bubble.right.fill",
                accessibilityDescription: "Aether"
            )
            button.image?.isTemplate = true
            button.target = self
            button.action = #selector(clicked)
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }
        statusItem = item
    }

    @objc private func clicked() {
        let event = NSApp.currentEvent
        let wantsMenu = event?.type == .rightMouseUp || event?.modifierFlags.contains(.control) == true
        if wantsMenu {
            statusItem?.menu = makeMenu()
            statusItem?.button?.performClick(nil)
            statusItem?.menu = nil
        } else {
            panel.toggle()
        }
    }

    private func makeMenu() -> NSMenu {
        let menu = NSMenu()
        menu.addItem(menuItem("New Chat", #selector(newChat), key: "n"))
        let privateChat = menuItem("New Private Chat", #selector(newPrivateChat), key: "n")
        privateChat.keyEquivalentModifierMask = [.command, .shift]
        menu.addItem(privateChat)
        menu.addItem(.separator())
        for provider in Provider.allCases {
            let item = menuItem(provider.displayName, #selector(selectProvider(_:)))
            item.representedObject = provider.rawValue
            item.state = chat.provider == provider ? .on : .off
            menu.addItem(item)
        }
        menu.addItem(.separator())
        menu.addItem(menuItem("Quit Aether", #selector(quit), key: "q"))
        return menu
    }

    private func menuItem(_ title: String, _ action: Selector, key: String = "") -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: key)
        item.target = self
        return item
    }

    @objc private func newChat() {
        chat.newChat()
        panel.show()
    }

    @objc private func newPrivateChat() {
        chat.newChat(isPrivate: true)
        panel.show()
    }

    @objc private func selectProvider(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String, let provider = Provider(rawValue: raw) else { return }
        chat.switchProvider(to: provider)
        panel.show()
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}

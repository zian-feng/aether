import AetherCore
import AppKit
import SwiftUI

/// Shows, hides, places and resizes the floating panel.
/// With no chat open it's the one-line bar; once a message is sent it grows into the full chat.
@MainActor
final class PanelController: NSObject, NSWindowDelegate {
    static let barSize = NSSize(width: 600, height: 93)
    static let chatSize = NSSize(width: 600, height: 620)

    private let chat: ChatController
    private var panel: FloatingPanel!
    private var hasBeenPlaced = false

    init(chat: ChatController) {
        self.chat = chat
        super.init()

        let root = RootView(
            chat: chat,
            onHide: { [weak self] in self?.hide() },
            onExpandedChange: { [weak self] expanded in self?.setExpanded(expanded, animated: true) }
        )
        panel = FloatingPanel(contentView: NSHostingView(rootView: root), size: Self.barSize)
        panel.delegate = self
    }

    var isVisible: Bool { panel.isVisible }

    func toggle() {
        if panel.isVisible, panel.isKeyWindow, NSApp.isActive {
            hide()
        } else {
            show()
        }
    }

    func show() {
        chat.panelWillShow()
        panel.level = Defaults[.keepOnTop] ? .floating : .normal
        setExpanded(chat.hasMessages, animated: false)
        if !hasBeenPlaced {
            placeNearTopCenter()
            hasBeenPlaced = true
        }
        NSApp.activate()
        panel.makeKeyAndOrderFront(nil)
    }

    func hide() {
        panel.orderOut(nil)
        chat.panelDidHide()
        NSApp.hide(nil) // gives focus back to the app you were using
    }

    /// Grows or shrinks the panel while keeping its top edge where it is.
    private func setExpanded(_ expanded: Bool, animated: Bool) {
        let size = expanded ? Self.chatSize : Self.barSize
        var frame = panel.frame
        guard frame.size != size else { return }
        let top = frame.maxY
        frame.size = size
        frame.origin.y = top - size.height
        let animate = animated && !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        panel.setFrame(frame, display: true, animate: animate)
        panel.invalidateShadow()
    }

    /// Like Spotlight: centred, a fifth of the way down the screen.
    private func placeNearTopCenter() {
        guard let screen = NSScreen.main else { return }
        let visible = screen.visibleFrame
        let size = panel.frame.size
        let origin = NSPoint(
            x: visible.midX - size.width / 2,
            y: visible.maxY - visible.height * 0.2 - size.height
        )
        panel.setFrameOrigin(origin)
    }

    // Esc / ⌘W hide rather than close.
    func windowShouldClose(_: NSWindow) -> Bool {
        hide()
        return false
    }
}

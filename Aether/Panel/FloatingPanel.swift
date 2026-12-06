import AppKit

/// A borderless window that floats above other apps and follows you across desktops.
final class FloatingPanel: NSPanel {
    init(contentView: NSView, size: NSSize) {
        super.init(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.borderless, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        isFloatingPanel = true
        level = .floating
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        hidesOnDeactivate = false
        isMovableByWindowBackground = true
        isReleasedWhenClosed = false
        backgroundColor = .clear // the SwiftUI view draws the rounded background
        isOpaque = false
        hasShadow = true
        self.contentView = contentView
    }

    // Borderless windows can't take keyboard input unless they say so.
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

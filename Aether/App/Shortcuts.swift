import KeyboardShortcuts

extension KeyboardShortcuts.Name {
    /// Shows or hides Aether from any app. ⌥Space by default; changeable in Settings (M5).
    static let togglePanel = Self("togglePanel", default: .init(.space, modifiers: [.option]))
}

import Foundation

/// The "When I come back" setting.
public enum ReturnBehavior: String, CaseIterable, Codable, Sendable {
    case keepSameChat
    case newChatAfterIdle
}

/// Decides whether showing the panel should start a fresh chat.
/// No timer runs: Aether records when the panel was hidden and compares on show.
public enum ReturnPolicy {
    public static let idleLimit: TimeInterval = 15 * 60

    public static func shouldStartNewChat(
        behavior: ReturnBehavior,
        hiddenAt: Date?,
        now: Date = .now
    ) -> Bool {
        guard behavior == .newChatAfterIdle, let hiddenAt else { return false }
        return now.timeIntervalSince(hiddenAt) >= idleLimit
    }
}

import Foundation

/// A chat provider the user signs in to with their own subscription.
public enum Provider: String, CaseIterable, Codable, Sendable {
    case claude
    case chatgpt

    public var displayName: String {
        switch self {
        case .claude: "Claude"
        case .chatgpt: "ChatGPT"
        }
    }
}

public struct ChatMessage: Equatable, Codable, Sendable {
    public enum Role: String, Codable, Sendable {
        case user
        case assistant
    }

    public var role: Role
    public var text: String

    public init(role: Role, text: String) {
        self.role = role
        self.text = text
    }
}

/// One conversation in the panel. There is no history in v1.0: only the current chat exists.
public struct Conversation: Equatable, Codable, Sendable {
    public var id: UUID
    public var provider: Provider
    /// Private chats (⇧⌘N) are never written to disk.
    public var isPrivate: Bool
    public var messages: [ChatMessage]
    /// Claude Code keeps context itself; we pass this back with `--resume` on the next message.
    public var claudeSessionID: String?

    public init(provider: Provider, isPrivate: Bool = false) {
        self.id = UUID()
        self.provider = provider
        self.isPrivate = isPrivate
        self.messages = []
        self.claudeSessionID = nil
    }
}

public enum ChatError: Error, Equatable, Sendable {
    case signedOut
    case usageExhausted(resetsAt: Date?)
    /// For example, Claude Code isn't installed.
    case backendMissing
    case failed(String)
}

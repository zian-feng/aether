import Foundation

/// One provider: send a conversation, get the reply back in pieces as it streams.
///
/// Real backends (`ChatGPTBackend`, `ClaudeCodeBackend`) are built after the M1 spike,
/// against the output captured in `Tests/AetherCoreTests/Fixtures/`.
public protocol ChatBackend: Sendable {
    var provider: Provider { get }
    func send(_ conversation: Conversation) -> AsyncThrowingStream<String, Error>
}

/// Stand-in backend for tests and SwiftUI previews.
public struct EchoBackend: ChatBackend {
    public let provider: Provider
    public let chunks: [String]

    public init(provider: Provider = .claude, chunks: [String]) {
        self.provider = provider
        self.chunks = chunks
    }

    public func send(_: Conversation) -> AsyncThrowingStream<String, Error> {
        let chunks = chunks
        return AsyncThrowingStream { continuation in
            for chunk in chunks {
                continuation.yield(chunk)
            }
            continuation.finish()
        }
    }
}

/// Aether only ever uses the user's subscription. Claude Code falls back to API billing
/// when these variables are set, so they are removed before it is launched.
public enum SubscriptionOnlyEnvironment {
    public static let blocked: Set<String> = [
        "ANTHROPIC_API_KEY",
        "ANTHROPIC_AUTH_TOKEN",
        "CLAUDE_CODE_USE_BEDROCK",
        "CLAUDE_CODE_USE_VERTEX",
    ]

    public static func forClaudeCode(from environment: [String: String]) -> [String: String] {
        environment.filter { !blocked.contains($0.key) }
    }
}

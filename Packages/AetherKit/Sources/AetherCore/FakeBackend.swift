import Foundation

/// Streams a placeholder reply word by word, like a real provider would.
/// Lets the whole UI be built and tried before the real backends exist.
public struct FakeBackend: ChatBackend {
    public let provider: Provider
    public let wordDelay: Duration

    public init(provider: Provider, wordDelay: Duration = .milliseconds(35)) {
        self.provider = provider
        self.wordDelay = wordDelay
    }

    public func send(_ conversation: Conversation) -> AsyncThrowingStream<String, Error> {
        let question = conversation.messages.last(where: { $0.role == .user })?.text ?? ""
        let reply = """
        This is a placeholder reply from \(provider.displayName). Real answers will stream in here \
        once the backend is connected. You asked: “\(question)”
        """
        let words = reply.split(separator: " ").map(String.init)
        let delay = wordDelay

        return AsyncThrowingStream { continuation in
            let task = Task {
                try? await Task.sleep(for: .milliseconds(400)) // "thinking"
                for (index, word) in words.enumerated() {
                    if Task.isCancelled { break }
                    continuation.yield(index == 0 ? word : " " + word)
                    try? await Task.sleep(for: delay)
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }
}

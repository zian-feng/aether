import AetherCore
import Foundation
import Observation

/// The current chat and everything the UI does with it.
@MainActor
@Observable
final class ChatController {
    var conversation: Conversation
    var draft = ""
    var isStreaming = false
    var errorMessage: String?
    /// Bumped whenever the panel opens, so the text field takes focus.
    var focusToken = 0

    var provider: Provider { conversation.provider }
    var hasMessages: Bool { !conversation.messages.isEmpty }

    private let store = CurrentChatStore.standard
    private let backends: [Provider: any ChatBackend]
    @ObservationIgnored private var streamTask: Task<Void, Never>?
    @ObservationIgnored private var hiddenAt: Date?

    /// Placeholder backends until M2/M3 connect the real ones.
    static let placeholderBackends: [Provider: any ChatBackend] = [
        .claude: FakeBackend(provider: .claude),
        .chatgpt: FakeBackend(provider: .chatgpt),
    ]

    init(backends: [Provider: any ChatBackend] = ChatController.placeholderBackends) {
        self.backends = backends
        conversation = CurrentChatStore.standard.load()
            ?? Conversation(provider: Defaults[.defaultProvider])
    }

    // MARK: Chats

    func newChat(isPrivate: Bool = false) {
        stop()
        conversation = Conversation(provider: conversation.provider, isPrivate: isPrivate)
        draft = ""
        errorMessage = nil
        persist()
    }

    /// Switching provider starts a fresh chat with that provider.
    func switchProvider(to provider: Provider) {
        guard provider != conversation.provider else { return }
        stop()
        conversation = Conversation(provider: provider, isPrivate: conversation.isPrivate)
        errorMessage = nil
        persist()
    }

    // MARK: Sending

    func send() {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !isStreaming, let backend = backends[conversation.provider] else { return }

        draft = ""
        errorMessage = nil
        conversation.messages.append(ChatMessage(role: .user, text: text))
        let request = conversation // what the backend sees: history plus the new question
        conversation.messages.append(ChatMessage(role: .assistant, text: ""))
        isStreaming = true

        streamTask = Task { [weak self] in
            var failure: String?
            do {
                for try await chunk in backend.send(request) {
                    self?.appendToReply(chunk)
                }
            } catch let error as ChatError {
                failure = ChatController.describe(error, provider: request.provider)
            } catch is CancellationError {
                // Stopped by the user.
            } catch {
                failure = error.localizedDescription
            }
            self?.finishStreaming(error: failure)
        }
    }

    func stop() {
        streamTask?.cancel()
        streamTask = nil
    }

    private func appendToReply(_ chunk: String) {
        guard let last = conversation.messages.indices.last else { return }
        conversation.messages[last].text += chunk
    }

    private func finishStreaming(error: String?) {
        isStreaming = false
        streamTask = nil
        errorMessage = error
        if let last = conversation.messages.last, last.role == .assistant, last.text.isEmpty {
            conversation.messages.removeLast()
        }
        persist()
    }

    // MARK: Panel lifecycle

    func panelWillShow() {
        if ReturnPolicy.shouldStartNewChat(behavior: Defaults[.returnBehavior], hiddenAt: hiddenAt) {
            newChat()
        }
        hiddenAt = nil
        focusToken += 1
    }

    func panelDidHide() {
        hiddenAt = .now
        persist()
    }

    private func persist() {
        try? store.save(conversation)
    }

    static func describe(_ error: ChatError, provider: Provider) -> String {
        switch error {
        case .signedOut:
            "You're signed out of \(provider.displayName)."
        case .usageExhausted:
            "You've used this period's \(provider.displayName) usage."
        case .backendMissing:
            provider == .claude ? "Claude Code isn't installed." : "\(provider.displayName) isn't set up yet."
        case let .failed(message):
            message
        }
    }
}

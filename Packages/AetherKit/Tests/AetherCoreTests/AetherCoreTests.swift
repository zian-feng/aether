import Foundation
import Testing
@testable import AetherCore

@Test func echoBackendStreamsChunksInOrder() async throws {
    let backend = EchoBackend(chunks: ["Hel", "lo"])
    var reply = ""
    for try await chunk in backend.send(Conversation(provider: .claude)) {
        reply += chunk
    }
    #expect(reply == "Hello")
}

@Test func apiKeysNeverReachClaudeCode() {
    let environment = [
        "PATH": "/usr/bin",
        "ANTHROPIC_API_KEY": "sk-test",
        "CLAUDE_CODE_USE_BEDROCK": "1",
    ]
    #expect(SubscriptionOnlyEnvironment.forClaudeCode(from: environment) == ["PATH": "/usr/bin"])
}

@Suite struct ReturnPolicyTests {
    let hidden = Date(timeIntervalSince1970: 1_000_000)

    @Test func keepSameChatNeverStartsANewOne() {
        let later = hidden.addingTimeInterval(3600)
        #expect(!ReturnPolicy.shouldStartNewChat(behavior: .keepSameChat, hiddenAt: hidden, now: later))
    }

    @Test func newChatAfterFifteenMinutes() {
        let later = hidden.addingTimeInterval(15 * 60)
        #expect(ReturnPolicy.shouldStartNewChat(behavior: .newChatAfterIdle, hiddenAt: hidden, now: later))
    }

    @Test func sameChatBeforeFifteenMinutes() {
        let later = hidden.addingTimeInterval(14 * 60)
        #expect(!ReturnPolicy.shouldStartNewChat(behavior: .newChatAfterIdle, hiddenAt: hidden, now: later))
    }

    @Test func neverHiddenMeansSameChat() {
        #expect(!ReturnPolicy.shouldStartNewChat(behavior: .newChatAfterIdle, hiddenAt: nil))
    }
}

@Suite struct CurrentChatStoreTests {
    let store = CurrentChatStore(
        fileURL: FileManager.default.temporaryDirectory
            .appending(path: "aether-tests-\(UUID().uuidString)/current-chat.json")
    )

    @Test func savesAndLoadsTheCurrentChat() throws {
        var chat = Conversation(provider: .chatgpt)
        chat.messages = [ChatMessage(role: .user, text: "Hi")]
        try store.save(chat)
        #expect(store.load() == chat)
        try store.clear()
    }

    @Test func privateChatsAreNeverWritten() throws {
        try store.save(Conversation(provider: .claude, isPrivate: true))
        #expect(store.load() == nil)
    }
}

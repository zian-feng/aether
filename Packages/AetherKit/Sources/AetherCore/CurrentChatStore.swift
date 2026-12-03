import Foundation

/// Saves the current chat as one JSON file so "Keep the same chat" survives a restart.
/// Private chats are never written. There is no database: v1.0 has no history.
public struct CurrentChatStore: Sendable {
    public let fileURL: URL

    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    /// ~/Library/Application Support/Aether/current-chat.json
    public static var standard: CurrentChatStore {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return CurrentChatStore(fileURL: base.appending(path: "Aether/current-chat.json"))
    }

    public func save(_ conversation: Conversation) throws {
        guard !conversation.isPrivate else {
            try clear()
            return
        }
        try FileManager.default.createDirectory(
            at: fileURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        let data = try JSONEncoder().encode(conversation)
        try data.write(to: fileURL, options: .atomic)
    }

    public func load() -> Conversation? {
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return try? JSONDecoder().decode(Conversation.self, from: data)
    }

    public func clear() throws {
        if FileManager.default.fileExists(atPath: fileURL.path) {
            try FileManager.default.removeItem(at: fileURL)
        }
    }
}

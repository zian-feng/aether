import AetherCore
import AetherDesign
import SwiftUI

/// The full chat: toolbar, messages, reply box, shortcut hints.
struct ChatPanelView: View {
    @Bindable var chat: ChatController
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            toolbar
            messages
            if let error = chat.errorMessage {
                Text(error)
                    .font(AetherFont.ui(12))
                    .foregroundStyle(AetherColor.danger)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 8)
            }
            composer
            HintBar(
                [
                    .init("⌥", "Space", label: "hide"),
                    .init("⌘N", label: "new chat"),
                    .init("⌘1", "⌘2", label: "switch"),
                ],
                trailing: chat.conversation.isPrivate ? "Private · not saved" : nil
            )
        }
        .onAppear { isFocused = true }
        .onChange(of: chat.focusToken) { isFocused = true }
    }

    // MARK: Toolbar

    private var toolbar: some View {
        HStack(spacing: 2) {
            ForEach(Provider.allCases, id: \.self) { provider in
                ProviderTab(
                    provider: provider,
                    isSelected: chat.provider == provider,
                    action: { chat.switchProvider(to: provider) }
                )
            }
            if chat.conversation.isPrivate {
                PrivateBadge().padding(.leading, 8)
            }
            Spacer()
            IconButton("plus", help: "New chat (⌘N)") { chat.newChat() }
            IconButton("eye.slash", help: "New private chat (⇧⌘N)", isOn: chat.conversation.isPrivate) {
                chat.newChat(isPrivate: true)
            }
        }
        .padding(.horizontal, 8)
        .frame(height: 40)
        .background(Color.primary.opacity(0.05))
        .overlay(alignment: .bottom) {
            Rectangle().fill(AetherColor.borderHairline).frame(height: 1)
        }
    }

    // MARK: Messages

    private var messages: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 18) {
                    ForEach(Array(chat.conversation.messages.enumerated()), id: \.offset) { index, message in
                        MessageRow(
                            message: message,
                            isStreaming: chat.isStreaming && index == chat.conversation.messages.count - 1
                        )
                        .id(index)
                    }
                }
                .padding(20)
            }
            .onChange(of: chat.conversation.messages.last?.text) {
                proxy.scrollTo(chat.conversation.messages.count - 1, anchor: .bottom)
            }
        }
    }

    // MARK: Composer

    private var composer: some View {
        HStack(alignment: .bottom, spacing: 10) {
            TextField("Reply…", text: $chat.draft, axis: .vertical)
                .lineLimit(1 ... 6)
                .textFieldStyle(.plain)
                .font(AetherFont.ui(13))
                .foregroundStyle(AetherColor.textPrimary)
                .focused($isFocused)
                .onSubmit { chat.send() }

            Button {
                chat.isStreaming ? chat.stop() : chat.send()
            } label: {
                Image(systemName: chat.isStreaming ? "stop.fill" : "arrow.up")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(AetherColor.bgBase)
                    .frame(width: 26, height: 26)
                    .background(AetherColor.textPrimary, in: Circle())
            }
            .buttonStyle(.plain)
            .help(chat.isStreaming ? "Stop (⌘.)" : "Send (↩)")
            .disabled(!chat.isStreaming && chat.draft.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .padding(12)
        .background(Color.primary.opacity(0.07), in: RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(AetherColor.borderHairline, lineWidth: 1)
        )
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
    }
}

struct ProviderTab: View {
    let provider: Provider
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Circle()
                    .fill(isSelected ? AetherColor.accent : .clear)
                    .frame(width: 6, height: 6)
                Text(provider.displayName)
            }
            .font(AetherFont.ui(13, weight: .medium))
            .foregroundStyle(isSelected ? AetherColor.textPrimary : AetherColor.textSecondary)
            .padding(.horizontal, 10)
            .frame(height: 28)
            .background(
                isSelected ? Color.primary.opacity(0.1) : .clear,
                in: RoundedRectangle(cornerRadius: AetherRadius.control)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct MessageRow: View {
    let message: ChatMessage
    let isStreaming: Bool

    var body: some View {
        switch message.role {
        case .user:
            HStack {
                Spacer(minLength: 80)
                Text(message.text)
                    .font(AetherFont.ui(13))
                    .foregroundStyle(AetherColor.textPrimary)
                    .textSelection(.enabled)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(Color.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .strokeBorder(AetherColor.borderHairline, lineWidth: 1)
                    )
            }
        case .assistant:
            if message.text.isEmpty, isStreaming {
                ProgressView()
                    .controlSize(.small)
                    .padding(.vertical, 4)
            } else {
                Text(LocalizedStringKey(message.text)) // renders **bold**, `code` and links
                    .font(AetherFont.ui(13))
                    .lineSpacing(3)
                    .foregroundStyle(AetherColor.textPrimary)
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

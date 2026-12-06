import AetherCore
import AetherDesign
import SwiftUI

/// The one-line bar shown when no chat is open.
struct ChatBarView: View {
    @Bindable var chat: ChatController
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: AetherSpacing.md) {
                ProviderMenu(chat: chat)

                TextField("Ask \(chat.provider.displayName) anything…", text: $chat.draft)
                    .textFieldStyle(.plain)
                    .font(AetherFont.ui(16))
                    .foregroundStyle(AetherColor.textPrimary)
                    .focused($isFocused)
                    .onSubmit { chat.send() }

                if chat.conversation.isPrivate {
                    PrivateBadge()
                }
                KeyChip("esc")
            }
            .padding(.horizontal, AetherSpacing.md)
            .frame(height: 60)

            HintBar(
                [
                    .init("↩", label: "send"),
                    .init("⌘1", "⌘2", label: "switch"),
                    .init("⇧⌘N", label: "private"),
                ],
                trailing: chat.conversation.isPrivate ? "Private chat · not saved" : "No chat open"
            )
        }
        .onAppear { isFocused = true }
        .onChange(of: chat.focusToken) { isFocused = true }
    }
}

/// Picks Claude or ChatGPT from the bar.
struct ProviderMenu: View {
    @Bindable var chat: ChatController

    var body: some View {
        Menu {
            ForEach(Provider.allCases, id: \.self) { provider in
                Button(provider.displayName) { chat.switchProvider(to: provider) }
            }
        } label: {
            HStack(spacing: 6) {
                Circle().fill(AetherColor.accent).frame(width: 6, height: 6)
                Text(chat.provider.displayName)
                    .font(AetherFont.ui(13, weight: .medium))
                    .foregroundStyle(AetherColor.textPrimary)
                Image(systemName: "chevron.down")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(AetherColor.textSecondary)
            }
            .padding(.horizontal, 10)
            .frame(height: 30)
            .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: AetherRadius.control))
            .overlay(
                RoundedRectangle(cornerRadius: AetherRadius.control)
                    .strokeBorder(AetherColor.borderHairline, lineWidth: 1)
            )
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
    }
}

struct PrivateBadge: View {
    var body: some View {
        Label("Private", systemImage: "eye.slash")
            .font(AetherFont.ui(11, weight: .medium))
            .foregroundStyle(AetherColor.textSecondary)
            .padding(.horizontal, 6)
            .frame(height: 20)
            .overlay(
                RoundedRectangle(cornerRadius: AetherRadius.chip)
                    .strokeBorder(AetherColor.borderStrong, lineWidth: 1)
            )
    }
}

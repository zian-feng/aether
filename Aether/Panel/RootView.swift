import AetherCore
import AetherDesign
import SwiftUI

/// Everything inside the floating panel: the bar when no chat is open, the chat once it starts.
struct RootView: View {
    @Bindable var chat: ChatController
    let onHide: () -> Void
    let onExpandedChange: (Bool) -> Void

    var body: some View {
        Group {
            if chat.hasMessages {
                ChatPanelView(chat: chat)
            } else {
                ChatBarView(chat: chat)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(.thickMaterial)
        .clipShape(RoundedRectangle(cornerRadius: AetherRadius.panel))
        .overlay(
            RoundedRectangle(cornerRadius: AetherRadius.panel)
                .strokeBorder(AetherColor.borderHairline, lineWidth: 1)
        )
        .onExitCommand(perform: onHide) // Esc
        .onChange(of: chat.hasMessages) { _, expanded in
            onExpandedChange(expanded)
        }
    }
}

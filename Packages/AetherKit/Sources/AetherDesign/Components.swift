import SwiftUI

/// A keyboard key, drawn as a small chip: ⌥ · Space · ⌘N
public struct KeyChip: View {
    let label: String

    public init(_ label: String) {
        self.label = label
    }

    public var body: some View {
        Text(label)
            .font(AetherFont.mono(11))
            .foregroundStyle(AetherColor.textSecondary)
            .padding(.horizontal, 5)
            .padding(.vertical, 1)
            .background(Color.primary.opacity(0.07), in: RoundedRectangle(cornerRadius: AetherRadius.chip))
            .overlay(
                RoundedRectangle(cornerRadius: AetherRadius.chip)
                    .strokeBorder(AetherColor.borderStrong, lineWidth: 1)
            )
    }
}

/// The strip of shortcut hints along the bottom of the bar and the panel.
public struct HintBar: View {
    public struct Hint: Identifiable {
        public let id = UUID()
        let keys: [String]
        let label: String

        public init(_ keys: String..., label: String) {
            self.keys = keys
            self.label = label
        }
    }

    let hints: [Hint]
    let trailing: String?

    public init(_ hints: [Hint], trailing: String? = nil) {
        self.hints = hints
        self.trailing = trailing
    }

    public var body: some View {
        HStack(spacing: 14) {
            ForEach(hints) { hint in
                HStack(spacing: 4) {
                    ForEach(hint.keys, id: \.self) { KeyChip($0) }
                    Text(hint.label)
                }
            }
            Spacer(minLength: 0)
            if let trailing {
                Text(trailing)
            }
        }
        .font(AetherFont.ui(11))
        .foregroundStyle(AetherColor.textSecondary)
        .padding(.horizontal, 14)
        .frame(height: 32)
        .background(Color.primary.opacity(0.04))
        .overlay(alignment: .top) {
            Rectangle().fill(AetherColor.borderHairline).frame(height: 1)
        }
    }
}

/// A small ghost icon button for toolbars.
public struct IconButton: View {
    let systemImage: String
    let help: String
    let isOn: Bool
    let action: () -> Void

    public init(_ systemImage: String, help: String, isOn: Bool = false, action: @escaping () -> Void) {
        self.systemImage = systemImage
        self.help = help
        self.isOn = isOn
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(isOn ? AetherColor.accent : AetherColor.textSecondary)
                .frame(width: 28, height: 28)
                .background(
                    isOn ? AetherColor.accent.opacity(0.14) : .clear,
                    in: RoundedRectangle(cornerRadius: AetherRadius.control)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(help)
        .accessibilityLabel(help)
    }
}

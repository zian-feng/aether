# Architecture

Everything runs on the user's Mac. There is no server.

```
Aether.app
├── Settings ─────────── UserDefaults, via the Defaults package (AetherCore/SettingsKeys.swift)
├── ChatGPT sign-in ──── Keychain
├── Current chat ─────── memory, plus one JSON file (AetherCore/CurrentChatStore.swift)
├── ChatGPT backend ──── HTTPS to OpenAI's Responses API, on the user's plan
└── Claude backend ───── runs the local Claude Code CLI, on the user's plan
```

## Rules

- **Subscription only.** No API keys, ever. Claude Code is launched with `SubscriptionOnlyEnvironment` so it can't fall back to API billing.
- **Never read other apps' credentials** (`~/.codex/auth.json`, Claude Code's stored login).
- **Out of usage means stop.** Show which plan ran out and when it resets. Never switch to another way of paying.
- **No history in v1.0.** Only the current chat exists. Private chats (⇧⌘N) are never written to disk.

## Session context

- ChatGPT: requests use `store: false`, so the whole conversation is sent with each message.
- Claude: Claude Code returns a session ID; the next message passes it back with `--resume`.
- A new chat (⌘N, or the 15-minute rule) starts a fresh conversation or session.

## Shortcuts

| Keys | Action |
| --- | --- |
| ⌥Space | Show or hide Aether (changeable) |
| ⌘N | New chat |
| ⇧⌘N | New private chat |
| ⌘1 / ⌘2 | Claude / ChatGPT |
| Esc | Hide |

## Code layout

- One manager per feature (`@MainActor final class`, `static let shared`, `start()`), started in order by `AppDelegate`.
- Folders by feature, never by type.
- `AetherCore` imports no AppKit, so it tests in seconds with `swift test`.

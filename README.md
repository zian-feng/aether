# Aether

A macOS menu bar app for quick answers from Claude and ChatGPT. Press ⌥Space, ask, get the reply in a floating panel, press ⌥Space to go back to what you were doing.

Aether runs only on subscriptions you already have:

- **ChatGPT** through OpenAI's *Sign in with ChatGPT* (uses your plan's included usage)
- **Claude** through your own Claude Code sign-in (uses your plan's monthly Agent SDK credit)

It never asks for an API key, so it can never cause a surprise bill.

## Requirements

- macOS 14 or later
- Xcode 16 or later
- For Claude: [Claude Code](https://docs.claude.com/en/docs/claude-code) installed and signed in with a Pro or Max plan
- For ChatGPT: a Go, Plus or Pro plan

## Repository layout

```
Aether.xcodeproj          the app (created in Xcode, see docs/SETUP.md)
Aether/                   app code: windows, menus, shortcuts, chat views
Packages/AetherKit/       code with no windows, tested with `swift test`
  Sources/AetherCore/     models, backends, settings keys, current-chat storage
  Sources/AetherDesign/   design tokens and shared SwiftUI components
  Tests/AetherCoreTests/
Config/Version.xcconfig   version and build number
docs/                     setup and architecture notes
```

## Development

```bash
swift test --package-path Packages/AetherKit
swiftformat .
```

See [docs/SETUP.md](docs/SETUP.md) for first-time setup.

## License

GPL-3.0. See [LICENSE](LICENSE).

Aether's structure is inspired by [Loop](https://github.com/mrkai77/loop) (also GPL-3.0). Any file adapted from Loop keeps Loop's copyright notice and says what was changed.

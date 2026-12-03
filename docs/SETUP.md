# First-time setup

The repo ships everything except the Xcode project, which is created in Xcode so its project file is valid.

## 1. Check the package builds

```bash
swift test --package-path Packages/AetherKit
```

All tests should pass before you touch Xcode.

## 2. Create the app project

1. Xcode → File → New → Project → macOS → **App**.
2. Product Name **Aether**, Interface **SwiftUI**, Language **Swift**, Testing System **Swift Testing**.
3. Save it in the **repo root** (the folder holding this `docs/` folder). Untick "Create Git repository": the repo already exists.

You should now have `Aether.xcodeproj` and an `Aether/` folder next to `Packages/`.

## 3. Configure the target

On the **Aether** target:

- **General → Minimum Deployments:** macOS 14.0
- **Info:** add `Application is agent (UIElement)` = `YES` (no Dock icon)
- **Signing & Capabilities:** your personal team for now. Under App Sandbox, enable **Outgoing Connections (Client)** and **Incoming Connections (Server)** (the ChatGPT sign-in listens on localhost). Running Claude Code from a sandboxed app may need the sandbox turned off; the M1 spike decides.

On the **project** (not the target) → Info → Configurations: set Debug and Release to `Config/Version.xcconfig`.

## 4. Add the packages

1. File → Add Package Dependencies → **Add Local…** → select `Packages/AetherKit`. Add **AetherCore** and **AetherDesign** to the Aether target.
2. File → Add Package Dependencies → `https://github.com/sindresorhus/KeyboardShortcuts` → add to the Aether target.
3. Also add `https://github.com/sindresorhus/Defaults` to the Aether target, so the app can read the settings keys.

## 5. Make the feature folders

Delete `ContentView.swift`, then create these groups under `Aether/`:

```
App/  ChatBar/  Panel/  Providers/  MenuBar/  Settings/  Onboarding/  Updates/  Resources/
```

Move `AetherApp.swift` into `App/`.

## 6. Build, then commit

Build once (⌘B), then:

```bash
git add -A
git commit -m "Create Aether app project"
git push
```

CI runs the package tests and the formatting check on every push.

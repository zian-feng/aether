import Defaults

// Every setting lives here, typed, in one place (the pattern borrowed from Loop).

extension Provider: Defaults.Serializable {}
extension ReturnBehavior: Defaults.Serializable {}

public extension Defaults.Keys {
    static let defaultProvider = Key<Provider>("defaultProvider", default: .claude)
    static let returnBehavior = Key<ReturnBehavior>("returnBehavior", default: .newChatAfterIdle)
    static let keepOnTop = Key<Bool>("keepOnTop", default: true)
    static let launchAtLogin = Key<Bool>("launchAtLogin", default: false)
}

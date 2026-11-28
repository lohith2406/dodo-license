import Foundation

/// Why activating or deactivating failed. `errorDescription` is a sentence you can show as is.
public enum LicenseError: Error, Equatable, Sendable, LocalizedError {
    /// No such key, or the field was empty. Usually a copying mistake.
    case notFound
    /// The key exists but was refunded, expired or disabled.
    case inactive
    /// The key's activation limit is used up, by another Mac or a lost one.
    case inUseElsewhere
    /// The key is for another product.
    case wrongProduct
    /// The Keychain wouldn't save the key (its activation was given back), or couldn't be
    /// read to deactivate it.
    case keychainFailed
    /// No answer from the license server: offline, a timeout, DNS.
    case offline
    /// An answer this package didn't expect, with the server's message if it sent one.
    case server(status: Int, message: String?)
    /// Another activation or deactivation is still running.
    case busy

    init(_ error: ProviderError) {
        switch error {
        case .keyNotFound: self = .notFound
        case .keyInactive: self = .inactive
        case .activationLimitReached: self = .inUseElsewhere
        case .wrongProduct: self = .wrongProduct
        case .unreachable: self = .offline
        case .server(let status, let message): self = .server(status: status, message: message)
        }
    }

    public var errorDescription: String? {
        description(appName: Self.appName)
    }

    /// The app's name as people see it, for the messages that name it. Nil outside an app
    /// bundle (tests, command-line tools), where those messages say "this app" instead.
    static let appName: String? = {
        guard Bundle.main.bundleURL.pathExtension == "app" else { return nil }
        let info = Bundle.main.infoDictionary
        return (info?["CFBundleDisplayName"] as? String) ?? (info?["CFBundleName"] as? String)
    }()

    /// The sentence for this error, naming `appName` where it helps: a key "isn't for Helix"
    /// says exactly what's wrong, and macOS's Keychain prompt asks about the app by name.
    func description(appName: String?) -> String {
        switch self {
        case .notFound:
            "That key wasn't found."
        case .inactive:
            "That key is no longer active."
        case .inUseElsewhere:
            "That key is in use on too many Macs. Deactivate it on one, then try again."
        case .wrongProduct:
            "That key isn't for \(appName ?? "this app")."
        case .keychainFailed:
            "Couldn't use your Keychain. Allow \(appName ?? "this app") when asked, then try again."
        case .offline:
            "Couldn't reach the license server. Check your connection and try again."
        case .server(let status, let message):
            message ?? "The license server had a problem (error \(status)). Try again in a moment."
        case .busy:
            "Still working on the last request. Try again in a moment."
        }
    }
}

import Foundation

struct AppSettings: Codable, Equatable {
    var captureEnabled: Bool = true
    var expansionEnabled: Bool = true
    var skipLikelySecrets: Bool = true
    var retentionDays: Int = 90
    var excludedApps: [String] = [
        "1Password",
        "Keychain Access",
        "Passwords",
        "System Settings"
    ]
}

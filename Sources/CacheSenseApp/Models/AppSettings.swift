import Foundation
import CacheSenseCore

struct AppSettings: Codable {
    var launchAtLogin: Bool = false
    var showScanNotification: Bool = true
    var showCleanNotification: Bool = true
    var enableAutoClean: Bool = false
    var autoCleanInterval: AutoCleanInterval = .weekly
    var defaultCleanLevel: SafetyLevel = .safe
    var requireConfirmation: Bool = true
}

enum AutoCleanInterval: String, Codable, CaseIterable {
    case daily = "Daily"
    case weekly = "Weekly"
    case monthly = "Monthly"
}

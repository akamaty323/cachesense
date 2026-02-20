import Foundation

/// Safety level for cache deletion
public enum SafetyLevel: String, Codable, CaseIterable {
    case safe = "SAFE"
    case moderate = "MODERATE"
    case caution = "CAUTION"

    public var description: String {
        switch self {
        case .safe: return "Always safe to delete, regenerated automatically"
        case .moderate: return "Safe, but may require app restart"
        case .caution: return "May affect functionality, use with care"
        }
    }

    public var color: String {
        switch self {
        case .safe: return "\u{001B}[0;32m"      // Green
        case .moderate: return "\u{001B}[0;33m"  // Yellow
        case .caution: return "\u{001B}[0;31m"   // Red
        }
    }
}

/// Category of cache
public enum CacheCategory: String, Codable, CaseIterable {
    case developer
    case browser
    case application
    case system
}

/// Represents a cache target that can be scanned and cleaned
public struct CacheTarget: Identifiable, Codable {
    public let id: String
    public let name: String
    public let path: String
    public let level: SafetyLevel
    public let category: CacheCategory
    public let description: String

    public init(
        id: String,
        name: String,
        path: String,
        level: SafetyLevel,
        category: CacheCategory,
        description: String
    ) {
        self.id = id
        self.name = name
        self.path = path
        self.level = level
        self.category = category
        self.description = description
    }

    /// Expands ~ to home directory
    public var expandedPath: String {
        if path.hasPrefix("~") {
            return path.replacingOccurrences(of: "~", with: FileManager.default.homeDirectoryForCurrentUser.path)
        }
        return path
    }

    /// Check if path contains glob pattern
    public var isGlobPattern: Bool {
        path.contains("*")
    }
}

/// Default cache targets
public struct CacheTargets {
    public static let all: [CacheTarget] = [
        // SAFE - Developer
        CacheTarget(
            id: "xcode",
            name: "Xcode DerivedData",
            path: "~/Library/Developer/Xcode/DerivedData",
            level: .safe,
            category: .developer,
            description: "Xcode build cache, regenerated on next build"
        ),
        CacheTarget(
            id: "xcode_archives",
            name: "Xcode Archives",
            path: "~/Library/Developer/Xcode/Archives",
            level: .safe,
            category: .developer,
            description: "Old Xcode archives for App Store submissions"
        ),
        CacheTarget(
            id: "npm",
            name: "npm Cache",
            path: "~/.npm",
            level: .safe,
            category: .developer,
            description: "npm package cache, re-downloaded on install"
        ),
        CacheTarget(
            id: "pnpm",
            name: "pnpm Cache",
            path: "~/Library/pnpm",
            level: .safe,
            category: .developer,
            description: "pnpm package cache"
        ),
        CacheTarget(
            id: "yarn",
            name: "Yarn Cache",
            path: "~/Library/Caches/Yarn",
            level: .safe,
            category: .developer,
            description: "Yarn package cache"
        ),
        CacheTarget(
            id: "homebrew",
            name: "Homebrew Cache",
            path: "~/Library/Caches/Homebrew",
            level: .safe,
            category: .developer,
            description: "Homebrew download cache"
        ),
        CacheTarget(
            id: "cocoapods",
            name: "CocoaPods Cache",
            path: "~/Library/Caches/CocoaPods",
            level: .safe,
            category: .developer,
            description: "CocoaPods pod cache"
        ),
        CacheTarget(
            id: "gradle",
            name: "Gradle Cache",
            path: "~/.gradle/caches",
            level: .safe,
            category: .developer,
            description: "Gradle build cache"
        ),
        CacheTarget(
            id: "pip",
            name: "pip Cache",
            path: "~/Library/Caches/pip",
            level: .safe,
            category: .developer,
            description: "Python pip package cache"
        ),
        CacheTarget(
            id: "cargo",
            name: "Cargo Cache",
            path: "~/.cargo/registry/cache",
            level: .safe,
            category: .developer,
            description: "Rust Cargo registry cache"
        ),
        CacheTarget(
            id: "go",
            name: "Go Build Cache",
            path: "~/Library/Caches/go-build",
            level: .safe,
            category: .developer,
            description: "Go build cache"
        ),

        // SAFE - Application
        CacheTarget(
            id: "adobe",
            name: "Adobe Cache",
            path: "~/Library/Caches/Adobe",
            level: .safe,
            category: .application,
            description: "Adobe application cache"
        ),
        CacheTarget(
            id: "shipit",
            name: "Electron Updates",
            path: "~/Library/Caches/*.ShipIt",
            level: .safe,
            category: .application,
            description: "Electron app update cache"
        ),

        // MODERATE - Developer
        CacheTarget(
            id: "vscode",
            name: "VS Code Cache",
            path: "~/Library/Application Support/Code/Cache",
            level: .moderate,
            category: .developer,
            description: "VS Code cache, may require restart"
        ),
        CacheTarget(
            id: "vscode_cacheddata",
            name: "VS Code CachedData",
            path: "~/Library/Application Support/Code/CachedData",
            level: .moderate,
            category: .developer,
            description: "VS Code cached data"
        ),

        // MODERATE - Browser
        CacheTarget(
            id: "chrome",
            name: "Chrome Cache",
            path: "~/Library/Caches/Google/Chrome",
            level: .moderate,
            category: .browser,
            description: "Chrome browser cache"
        ),
        CacheTarget(
            id: "safari",
            name: "Safari Cache",
            path: "~/Library/Caches/com.apple.Safari",
            level: .moderate,
            category: .browser,
            description: "Safari browser cache"
        ),
        CacheTarget(
            id: "firefox",
            name: "Firefox Cache",
            path: "~/Library/Caches/Firefox",
            level: .moderate,
            category: .browser,
            description: "Firefox browser cache"
        ),

        // MODERATE - Application
        CacheTarget(
            id: "spotify",
            name: "Spotify Cache",
            path: "~/Library/Caches/com.spotify.client",
            level: .moderate,
            category: .application,
            description: "Spotify streaming cache"
        ),
        CacheTarget(
            id: "slack",
            name: "Slack Cache",
            path: "~/Library/Caches/com.tinyspeck.slackmacgap",
            level: .moderate,
            category: .application,
            description: "Slack application cache"
        ),
        CacheTarget(
            id: "discord",
            name: "Discord Cache",
            path: "~/Library/Caches/com.hnc.Discord",
            level: .moderate,
            category: .application,
            description: "Discord application cache"
        ),
        CacheTarget(
            id: "logs",
            name: "Application Logs",
            path: "~/Library/Logs",
            level: .moderate,
            category: .system,
            description: "Application log files"
        ),

        // CAUTION
        CacheTarget(
            id: "ios_simulator",
            name: "iOS Simulator Cache",
            path: "~/Library/Developer/CoreSimulator/Caches",
            level: .caution,
            category: .developer,
            description: "iOS Simulator cache, may need to recreate simulators"
        ),
        CacheTarget(
            id: "cloudkit",
            name: "iCloud Cache",
            path: "~/Library/Caches/CloudKit",
            level: .caution,
            category: .system,
            description: "iCloud sync cache, may slow down sync"
        ),
    ]

    public static var developerTargets: [CacheTarget] {
        all.filter { $0.category == .developer }
    }

    public static var safeTargets: [CacheTarget] {
        all.filter { $0.level == .safe }
    }

    public static var safeAndModerateTargets: [CacheTarget] {
        all.filter { $0.level == .safe || $0.level == .moderate }
    }
}

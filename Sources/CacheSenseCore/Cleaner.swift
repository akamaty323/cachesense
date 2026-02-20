import Foundation

/// Result of cleaning a cache target
public struct CleanResult {
    public let target: CacheTarget
    public let freedSize: UInt64
    public let success: Bool
    public let error: Error?

    public init(target: CacheTarget, freedSize: UInt64, success: Bool, error: Error? = nil) {
        self.target = target
        self.freedSize = freedSize
        self.success = success
        self.error = error
    }

    public var formattedFreedSize: String {
        ByteCountFormatter.string(fromByteCount: Int64(freedSize), countStyle: .file)
    }
}

/// Summary of cleaning operation
public struct CleanSummary {
    public let results: [CleanResult]
    public let totalFreed: UInt64
    public let successCount: Int
    public let failureCount: Int

    public init(results: [CleanResult]) {
        self.results = results
        self.totalFreed = results.filter { $0.success }.reduce(0) { $0 + $1.freedSize }
        self.successCount = results.filter { $0.success }.count
        self.failureCount = results.filter { !$0.success }.count
    }

    public var formattedTotalFreed: String {
        ByteCountFormatter.string(fromByteCount: Int64(totalFreed), countStyle: .file)
    }
}

/// Cleaner for removing cache files
public actor Cleaner {
    private let fileManager = FileManager.default
    private let scanner = Scanner()

    public init() {}

    /// Clean all provided cache targets
    public func clean(targets: [CacheTarget], dryRun: Bool = false) async -> CleanSummary {
        var results: [CleanResult] = []

        for target in targets {
            let result = await cleanTarget(target, dryRun: dryRun)
            results.append(result)
        }

        return CleanSummary(results: results)
    }

    /// Clean a single cache target
    private func cleanTarget(_ target: CacheTarget, dryRun: Bool) async -> CleanResult {
        let path = target.expandedPath

        // First, get the size
        let scanSummary = await scanner.scan(targets: [target])
        guard let scanResult = scanSummary.results.first, scanResult.size > 0 else {
            return CleanResult(target: target, freedSize: 0, success: true)
        }

        if dryRun {
            return CleanResult(target: target, freedSize: scanResult.size, success: true)
        }

        // Handle glob patterns
        if target.isGlobPattern {
            return await cleanGlobPattern(target, estimatedSize: scanResult.size)
        }

        // Remove directory contents
        do {
            try removeDirectoryContents(at: path)
            return CleanResult(target: target, freedSize: scanResult.size, success: true)
        } catch {
            return CleanResult(target: target, freedSize: 0, success: false, error: error)
        }
    }

    /// Clean paths matching a glob pattern
    private func cleanGlobPattern(_ target: CacheTarget, estimatedSize: UInt64) async -> CleanResult {
        let path = target.expandedPath
        let parentPath = (path as NSString).deletingLastPathComponent
        let pattern = (path as NSString).lastPathComponent

        guard let contents = try? fileManager.contentsOfDirectory(atPath: parentPath) else {
            return CleanResult(target: target, freedSize: 0, success: false)
        }

        var errors: [Error] = []

        for item in contents {
            if matchesPattern(item, pattern: pattern) {
                let itemPath = (parentPath as NSString).appendingPathComponent(item)
                do {
                    try fileManager.removeItem(atPath: itemPath)
                } catch {
                    errors.append(error)
                }
            }
        }

        if errors.isEmpty {
            return CleanResult(target: target, freedSize: estimatedSize, success: true)
        } else {
            return CleanResult(target: target, freedSize: 0, success: false, error: errors.first)
        }
    }

    /// Check if filename matches glob pattern (simple * wildcard)
    private func matchesPattern(_ filename: String, pattern: String) -> Bool {
        if pattern == "*" { return true }

        let regex = pattern
            .replacingOccurrences(of: ".", with: "\\.")
            .replacingOccurrences(of: "*", with: ".*")

        return filename.range(of: "^\(regex)$", options: .regularExpression) != nil
    }

    /// Remove contents of a directory without removing the directory itself
    private func removeDirectoryContents(at path: String) throws {
        let contents = try fileManager.contentsOfDirectory(atPath: path)

        for item in contents {
            let itemPath = (path as NSString).appendingPathComponent(item)
            try fileManager.removeItem(atPath: itemPath)
        }
    }
}

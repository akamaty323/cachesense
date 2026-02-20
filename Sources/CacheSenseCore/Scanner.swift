import Foundation

/// Result of scanning a cache target
public struct ScanResult: Identifiable {
    public let id: String
    public let target: CacheTarget
    public let size: UInt64
    public let exists: Bool
    public let error: Error?

    public init(target: CacheTarget, size: UInt64, exists: Bool, error: Error? = nil) {
        self.id = target.id
        self.target = target
        self.size = size
        self.exists = exists
        self.error = error
    }

    public var formattedSize: String {
        ByteCountFormatter.string(fromByteCount: Int64(size), countStyle: .file)
    }
}

/// Summary of scan results
public struct ScanSummary {
    public let results: [ScanResult]
    public let safeSize: UInt64
    public let moderateSize: UInt64
    public let cautionSize: UInt64
    public let totalSize: UInt64

    public init(results: [ScanResult]) {
        self.results = results.filter { $0.size > 0 }

        self.safeSize = results
            .filter { $0.target.level == .safe }
            .reduce(0) { $0 + $1.size }

        self.moderateSize = results
            .filter { $0.target.level == .moderate }
            .reduce(0) { $0 + $1.size }

        self.cautionSize = results
            .filter { $0.target.level == .caution }
            .reduce(0) { $0 + $1.size }

        self.totalSize = safeSize + moderateSize + cautionSize
    }

    public var formattedSafeSize: String {
        ByteCountFormatter.string(fromByteCount: Int64(safeSize), countStyle: .file)
    }

    public var formattedModerateSize: String {
        ByteCountFormatter.string(fromByteCount: Int64(moderateSize), countStyle: .file)
    }

    public var formattedCautionSize: String {
        ByteCountFormatter.string(fromByteCount: Int64(cautionSize), countStyle: .file)
    }

    public var formattedTotalSize: String {
        ByteCountFormatter.string(fromByteCount: Int64(totalSize), countStyle: .file)
    }
}

/// Scanner for finding and measuring cache sizes
public actor Scanner {
    private let fileManager = FileManager.default

    public init() {}

    /// Scan all provided cache targets
    public func scan(targets: [CacheTarget]) async -> ScanSummary {
        var results: [ScanResult] = []

        for target in targets {
            let result = await scanTarget(target)
            results.append(result)
        }

        return ScanSummary(results: results)
    }

    /// Scan a single cache target
    private func scanTarget(_ target: CacheTarget) async -> ScanResult {
        let path = target.expandedPath

        // Handle glob patterns
        if target.isGlobPattern {
            return await scanGlobPattern(target)
        }

        // Check if path exists
        var isDirectory: ObjCBool = false
        guard fileManager.fileExists(atPath: path, isDirectory: &isDirectory),
              isDirectory.boolValue else {
            return ScanResult(target: target, size: 0, exists: false)
        }

        do {
            let size = try calculateDirectorySize(at: path)
            return ScanResult(target: target, size: size, exists: true)
        } catch {
            return ScanResult(target: target, size: 0, exists: true, error: error)
        }
    }

    /// Scan paths matching a glob pattern
    private func scanGlobPattern(_ target: CacheTarget) async -> ScanResult {
        let path = target.expandedPath
        let parentPath = (path as NSString).deletingLastPathComponent
        let pattern = (path as NSString).lastPathComponent

        guard let contents = try? fileManager.contentsOfDirectory(atPath: parentPath) else {
            return ScanResult(target: target, size: 0, exists: false)
        }

        var totalSize: UInt64 = 0
        var found = false

        for item in contents {
            if matchesPattern(item, pattern: pattern) {
                let itemPath = (parentPath as NSString).appendingPathComponent(item)
                var isDirectory: ObjCBool = false

                if fileManager.fileExists(atPath: itemPath, isDirectory: &isDirectory),
                   isDirectory.boolValue {
                    found = true
                    if let size = try? calculateDirectorySize(at: itemPath) {
                        totalSize += size
                    }
                }
            }
        }

        return ScanResult(target: target, size: totalSize, exists: found)
    }

    /// Check if filename matches glob pattern (simple * wildcard)
    private func matchesPattern(_ filename: String, pattern: String) -> Bool {
        if pattern == "*" { return true }

        let regex = pattern
            .replacingOccurrences(of: ".", with: "\\.")
            .replacingOccurrences(of: "*", with: ".*")

        return filename.range(of: "^\(regex)$", options: .regularExpression) != nil
    }

    /// Calculate total size of a directory
    private func calculateDirectorySize(at path: String) throws -> UInt64 {
        var totalSize: UInt64 = 0

        guard let enumerator = fileManager.enumerator(
            at: URL(fileURLWithPath: path),
            includingPropertiesForKeys: [.fileSizeKey, .isDirectoryKey],
            options: [.skipsHiddenFiles]
        ) else {
            return 0
        }

        for case let fileURL as URL in enumerator {
            let resourceValues = try fileURL.resourceValues(forKeys: [.fileSizeKey, .isDirectoryKey])

            if resourceValues.isDirectory == false {
                totalSize += UInt64(resourceValues.fileSize ?? 0)
            }
        }

        return totalSize
    }
}

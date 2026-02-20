import ArgumentParser
import CacheSenseCore
import Foundation

@main
struct CacheSense: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "cachesense",
        abstract: "Transparent macOS Cache Cleaner",
        version: "0.1.0",
        subcommands: [Scan.self, Clean.self, List.self],
        defaultSubcommand: Scan.self
    )
}

// MARK: - Scan Command

struct Scan: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "Scan caches and show sizes"
    )

    @Flag(name: .long, help: "Only scan developer-related caches")
    var dev: Bool = false

    func run() async throws {
        printHeader()

        let targets = dev ? CacheTargets.developerTargets : CacheTargets.all
        print(dev ? "Scanning developer caches..." : "Scanning all caches...")
        print()

        let scanner = Scanner()
        let summary = await scanner.scan(targets: targets)

        printScanResults(summary)
    }
}

// MARK: - Clean Command

struct Clean: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "Clean caches"
    )

    @Flag(name: .long, help: "Only clean SAFE level caches")
    var safe: Bool = false

    @Flag(name: .long, help: "Clean SAFE + MODERATE caches")
    var deep: Bool = false

    @Flag(name: .long, help: "Only clean developer-related caches")
    var dev: Bool = false

    @Flag(name: .long, help: "Dry run - show what would be deleted")
    var dry: Bool = false

    @Flag(name: [.customShort("y"), .long], help: "Skip confirmation prompt")
    var yes: Bool = false

    func run() async throws {
        printHeader()

        // Determine which targets to clean
        var targets: [CacheTarget]
        if deep {
            targets = CacheTargets.safeAndModerateTargets
        } else {
            targets = CacheTargets.safeTargets
        }

        if dev {
            targets = targets.filter { $0.category == .developer }
        }

        if dry {
            print("\u{001B}[0;33m[DRY RUN]\u{001B}[0m No files will be deleted")
            print()
        }

        // Scan first to show what will be cleaned
        let scanner = Scanner()
        let scanSummary = await scanner.scan(targets: targets)

        guard !scanSummary.results.isEmpty else {
            print("No caches found to clean.")
            return
        }

        // Show what will be cleaned
        print("\u{001B}[1mThe following caches will be cleaned:\u{001B}[0m")
        print()

        for result in scanSummary.results {
            let color = result.target.level.color
            print("  \(color)[\(result.target.level.rawValue)]\u{001B}[0m \(result.target.name) (\(result.formattedSize))")
        }

        print()
        print("\u{001B}[1mTotal space to free: \(scanSummary.formattedTotalSize)\u{001B}[0m")
        print()

        // Confirm
        if !yes && !dry {
            print("Proceed with cleanup? [y/N] ", terminator: "")
            guard let response = readLine()?.lowercased(), response == "y" || response == "yes" else {
                print("Cancelled.")
                return
            }
        }

        if dry {
            print("\u{001B}[0;32mDry run complete.\u{001B}[0m Run without --dry to actually clean.")
            return
        }

        // Perform cleanup
        print()
        print("\u{001B}[1mCleaning...\u{001B}[0m")

        let cleaner = Cleaner()
        let cleanSummary = await cleaner.clean(targets: targets)

        for result in cleanSummary.results {
            if result.success {
                print("  Cleaning \(result.target.name)... \u{001B}[0;32mdone\u{001B}[0m (\(result.formattedFreedSize))")
            } else {
                print("  Cleaning \(result.target.name)... \u{001B}[0;31mfailed\u{001B}[0m")
            }
        }

        print()
        print("\u{001B}[0;32m\u{001B}[1mCleanup complete!\u{001B}[0m Freed \(cleanSummary.formattedTotalFreed)")
    }
}

// MARK: - List Command

struct List: ParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "List all cache targets"
    )

    func run() throws {
        printHeader()
        print("\u{001B}[1mAvailable cache targets:\u{001B}[0m")
        print()

        let header = String(format: "\u{001B}[1m%-12s %-15s %-40s\u{001B}[0m", "LEVEL", "ID", "DESCRIPTION")
        print(header)
        print(String(repeating: "-", count: 12) + " " +
              String(repeating: "-", count: 15) + " " +
              String(repeating: "-", count: 40))

        for target in CacheTargets.all {
            let color = target.level.color
            let row = String(format: "%@%-12s\u{001B}[0m %-15s %-40s",
                           color,
                           "[\(target.level.rawValue)]" as NSString,
                           target.id as NSString,
                           target.name as NSString)
            print(row)
        }

        print()
        print("\u{001B}[1mSafety Levels:\u{001B}[0m")
        print("  \u{001B}[0;32mSAFE\u{001B}[0m     - Always safe to delete, regenerated automatically")
        print("  \u{001B}[0;33mMODERATE\u{001B}[0m - Safe, but may require app restart")
        print("  \u{001B}[0;31mCAUTION\u{001B}[0m  - May affect functionality, use with care")
    }
}

// MARK: - Helpers

func printHeader() {
    print()
    print("\u{001B}[1m\u{001B}[0;36m╔═══════════════════════════════════════════════════════════╗\u{001B}[0m")
    print("\u{001B}[1m\u{001B}[0;36m║\u{001B}[0m  \u{001B}[1mCacheSense\u{001B}[0m v0.1.0 - macOS Cache Cleaner               \u{001B}[1m\u{001B}[0;36m║\u{001B}[0m")
    print("\u{001B}[1m\u{001B}[0;36m╚═══════════════════════════════════════════════════════════╝\u{001B}[0m")
    print()
}

func printScanResults(_ summary: ScanSummary) {
    let header = String(format: "\u{001B}[1m%-12s %-35s %12s\u{001B}[0m", "LEVEL", "CACHE", "SIZE")
    print(header)
    print(String(repeating: "-", count: 12) + " " +
          String(repeating: "-", count: 35) + " " +
          String(repeating: "-", count: 12))

    for result in summary.results {
        let color = result.target.level.color
        let row = String(format: "%@%-12s\u{001B}[0m %-35s %12s",
                       color,
                       "[\(result.target.level.rawValue)]" as NSString,
                       result.target.name as NSString,
                       result.formattedSize as NSString)
        print(row)
    }

    print()
    print(String(repeating: "-", count: 12) + " " +
          String(repeating: "-", count: 35) + " " +
          String(repeating: "-", count: 12))
    print()
    print("\u{001B}[1mSummary:\u{001B}[0m")
    print("  \u{001B}[0;32mSAFE\u{001B}[0m     : \(summary.formattedSafeSize)")
    print("  \u{001B}[0;33mMODERATE\u{001B}[0m : \(summary.formattedModerateSize)")
    print("  \u{001B}[0;31mCAUTION\u{001B}[0m  : \(summary.formattedCautionSize)")
    print()
    print("  \u{001B}[1mTOTAL\u{001B}[0m    : \(summary.formattedTotalSize)")
    print()
    print("\u{001B}[0;36mTip:\u{001B}[0m Run 'cachesense clean --safe --dry' to preview safe cleanup")
}

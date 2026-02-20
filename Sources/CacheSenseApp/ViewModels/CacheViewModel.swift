import Foundation
import CacheSenseCore

@MainActor
final class CacheViewModel {
    private let scanner = Scanner()
    private let cleaner = Cleaner()

    func scan(targets: [CacheTarget]) async -> ScanSummary {
        await scanner.scan(targets: targets)
    }

    func clean(targets: [CacheTarget], dryRun: Bool = false) async -> CleanSummary {
        await cleaner.clean(targets: targets, dryRun: dryRun)
    }

    func getTargets(for level: SafetyLevel?) -> [CacheTarget] {
        guard let level = level else {
            return CacheTargets.all
        }
        return CacheTargets.all.filter { $0.level == level }
    }

    func getSelectedTargets(from ids: Set<String>) -> [CacheTarget] {
        CacheTargets.all.filter { ids.contains($0.id) }
    }
}

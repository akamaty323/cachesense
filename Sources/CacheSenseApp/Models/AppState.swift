import Foundation
import CacheSenseCore

@Observable
final class AppState {
    enum ScanState: Equatable {
        case idle
        case scanning
        case scanned(ScanSummary)
        case cleaning
        case cleaned(CleanSummary)
        case error(String)

        static func == (lhs: ScanState, rhs: ScanState) -> Bool {
            switch (lhs, rhs) {
            case (.idle, .idle): return true
            case (.scanning, .scanning): return true
            case (.scanned, .scanned): return true
            case (.cleaning, .cleaning): return true
            case (.cleaned, .cleaned): return true
            case (.error(let a), .error(let b)): return a == b
            default: return false
            }
        }
    }

    var scanState: ScanState = .idle
    var lastScanDate: Date?
    var selectedTargets: Set<String> = Set(CacheTargets.safeTargets.map { $0.id })
    var settings = AppSettings()

    var totalSize: String {
        switch scanState {
        case .scanned(let summary):
            return summary.formattedTotalSize
        case .cleaned(let summary):
            return summary.formattedTotalFreed
        default:
            return "--"
        }
    }

    var isWorking: Bool {
        switch scanState {
        case .scanning, .cleaning:
            return true
        default:
            return false
        }
    }

    var scanResults: [ScanResult] {
        if case .scanned(let summary) = scanState {
            return summary.results
        }
        return []
    }
}

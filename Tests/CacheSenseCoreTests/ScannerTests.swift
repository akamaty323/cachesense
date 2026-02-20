import XCTest
@testable import CacheSenseCore

final class ScannerTests: XCTestCase {

    func testCacheTargetsNotEmpty() {
        XCTAssertFalse(CacheTargets.all.isEmpty)
    }

    func testSafeTargetsAreSafe() {
        for target in CacheTargets.safeTargets {
            XCTAssertEqual(target.level, .safe)
        }
    }

    func testDeveloperTargetsAreDeveloper() {
        for target in CacheTargets.developerTargets {
            XCTAssertEqual(target.category, .developer)
        }
    }

    func testExpandedPath() {
        let target = CacheTarget(
            id: "test",
            name: "Test",
            path: "~/Library/Caches/Test",
            level: .safe,
            category: .developer,
            description: "Test cache"
        )

        let expanded = target.expandedPath
        XCTAssertFalse(expanded.hasPrefix("~"))
        XCTAssertTrue(expanded.contains("/Library/Caches/Test"))
    }

    func testGlobPatternDetection() {
        let globTarget = CacheTarget(
            id: "glob",
            name: "Glob",
            path: "~/Library/Caches/*.ShipIt",
            level: .safe,
            category: .application,
            description: "Glob test"
        )

        let normalTarget = CacheTarget(
            id: "normal",
            name: "Normal",
            path: "~/Library/Caches/Test",
            level: .safe,
            category: .application,
            description: "Normal test"
        )

        XCTAssertTrue(globTarget.isGlobPattern)
        XCTAssertFalse(normalTarget.isGlobPattern)
    }

    func testSafetyLevelColors() {
        XCTAssertTrue(SafetyLevel.safe.color.contains("32"))  // Green
        XCTAssertTrue(SafetyLevel.moderate.color.contains("33"))  // Yellow
        XCTAssertTrue(SafetyLevel.caution.color.contains("31"))  // Red
    }

    func testScanNonExistentPath() async {
        let scanner = Scanner()
        let target = CacheTarget(
            id: "nonexistent",
            name: "Non-existent",
            path: "~/Library/Caches/NonExistentPath12345",
            level: .safe,
            category: .developer,
            description: "Does not exist"
        )

        let summary = await scanner.scan(targets: [target])
        XCTAssertTrue(summary.results.isEmpty || summary.results.first?.size == 0)
    }
}

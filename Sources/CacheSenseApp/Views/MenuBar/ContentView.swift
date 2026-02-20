import SwiftUI
import CacheSenseCore

struct ContentView: View {
    @Environment(AppState.self) private var appState
    @State private var viewModel = CacheViewModel()

    var body: some View {
        VStack(spacing: 0) {
            HeaderView()

            Divider()

            ActionButtonsView(
                onScan: performScan,
                onClean: performClean
            )

            Divider()

            CacheListView()

            Divider()

            FooterView()
        }
        .frame(width: 320)
    }

    private func performScan() async {
        appState.scanState = .scanning
        let targets = viewModel.getSelectedTargets(from: appState.selectedTargets)
        let summary = await viewModel.scan(targets: targets)
        appState.scanState = .scanned(summary)
        appState.lastScanDate = Date()
    }

    private func performClean() async {
        appState.scanState = .cleaning
        let targets = viewModel.getSelectedTargets(from: appState.selectedTargets)
        let summary = await viewModel.clean(targets: targets)
        appState.scanState = .cleaned(summary)
    }
}

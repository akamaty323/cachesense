import SwiftUI

struct ActionButtonsView: View {
    let onScan: () async -> Void
    let onClean: () async -> Void

    @Environment(AppState.self) private var appState

    var body: some View {
        HStack(spacing: 12) {
            Button {
                Task { await onScan() }
            } label: {
                Label("Scan", systemImage: "magnifyingglass")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.blue)
            .disabled(appState.isWorking)

            Button {
                Task { await onClean() }
            } label: {
                Label("Clean", systemImage: "trash")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.green)
            .disabled(appState.isWorking || !canClean)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }

    private var canClean: Bool {
        if case .scanned(let summary) = appState.scanState {
            return summary.totalSize > 0
        }
        return false
    }
}

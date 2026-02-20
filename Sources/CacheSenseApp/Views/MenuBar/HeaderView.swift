import SwiftUI

struct HeaderView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text("CacheSense")
                    .font(.headline)
                Spacer()
                statusBadge
            }

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(statusLabel)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(appState.totalSize)
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(sizeColor)
                }
                Spacer()
            }

            if appState.isWorking {
                ProgressView()
                    .progressViewStyle(.linear)
            }
        }
        .padding()
    }

    @ViewBuilder
    private var statusBadge: some View {
        switch appState.scanState {
        case .idle:
            badgeView("Ready", color: .gray)
        case .scanning:
            badgeView("Scanning...", color: .blue)
        case .scanned:
            badgeView("Scanned", color: .green)
        case .cleaning:
            badgeView("Cleaning...", color: .orange)
        case .cleaned:
            badgeView("Cleaned!", color: .green)
        case .error:
            badgeView("Error", color: .red)
        }
    }

    private func badgeView(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.caption)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(color.opacity(0.2))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }

    private var statusLabel: String {
        switch appState.scanState {
        case .idle:
            return "Ready to scan"
        case .scanning:
            return "Scanning caches..."
        case .scanned:
            return "Recoverable Space"
        case .cleaning:
            return "Cleaning..."
        case .cleaned:
            return "Space Freed"
        case .error(let msg):
            return "Error: \(msg)"
        }
    }

    private var sizeColor: Color {
        switch appState.scanState {
        case .cleaned:
            return .green
        case .error:
            return .red
        default:
            return .primary
        }
    }
}

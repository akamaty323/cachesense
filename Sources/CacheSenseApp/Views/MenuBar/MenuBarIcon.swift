import SwiftUI

struct MenuBarIcon: View {
    let state: AppState.ScanState

    var body: some View {
        Image(systemName: iconName)
            .symbolRenderingMode(.hierarchical)
            .foregroundStyle(iconColor)
    }

    private var iconName: String {
        switch state {
        case .idle:
            return "circle.dashed"
        case .scanning:
            return "arrow.triangle.2.circlepath"
        case .scanned:
            return "checkmark.circle"
        case .cleaning:
            return "trash"
        case .cleaned:
            return "checkmark.circle.fill"
        case .error:
            return "exclamationmark.triangle"
        }
    }

    private var iconColor: Color {
        switch state {
        case .idle: return .primary
        case .scanning: return .blue
        case .scanned: return .green
        case .cleaning: return .orange
        case .cleaned: return .green
        case .error: return .red
        }
    }
}

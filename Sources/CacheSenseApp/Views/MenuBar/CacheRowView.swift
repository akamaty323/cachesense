import SwiftUI
import CacheSenseCore

struct CacheRowView: View {
    let target: CacheTarget

    @Environment(AppState.self) private var appState

    var body: some View {
        HStack {
            Toggle(isOn: isSelected) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(target.name)
                            .font(.subheadline)
                        Text(target.description)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    Spacer()
                    Text(sizeText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
            }
            .toggleStyle(.checkbox)
        }
        .padding(.horizontal)
        .padding(.vertical, 4)
    }

    private var isSelected: Binding<Bool> {
        Binding(
            get: { appState.selectedTargets.contains(target.id) },
            set: { newValue in
                if newValue {
                    appState.selectedTargets.insert(target.id)
                } else {
                    appState.selectedTargets.remove(target.id)
                }
            }
        )
    }

    private var sizeText: String {
        if let result = appState.scanResults.first(where: { $0.id == target.id }) {
            return result.formattedSize
        }
        return "--"
    }
}

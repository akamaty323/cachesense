import SwiftUI
import CacheSenseCore

struct TargetSettingsTab: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        List {
            ForEach(CacheCategory.allCases, id: \.self) { category in
                Section(category.rawValue.capitalized) {
                    ForEach(targetsFor(category)) { target in
                        TargetRow(target: target)
                    }
                }
            }
        }
    }

    private func targetsFor(_ category: CacheCategory) -> [CacheTarget] {
        CacheTargets.all.filter { $0.category == category }
    }
}

struct TargetRow: View {
    let target: CacheTarget
    @Environment(AppState.self) private var appState

    var body: some View {
        Toggle(isOn: isEnabled) {
            HStack {
                VStack(alignment: .leading) {
                    Text(target.name)
                    Text(target.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text(target.level.rawValue)
                    .font(.caption)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(levelColor.opacity(0.2))
                    .foregroundStyle(levelColor)
                    .clipShape(Capsule())
            }
        }
        .toggleStyle(.switch)
    }

    private var isEnabled: Binding<Bool> {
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

    private var levelColor: Color {
        switch target.level {
        case .safe: return .green
        case .moderate: return .yellow
        case .caution: return .red
        }
    }
}

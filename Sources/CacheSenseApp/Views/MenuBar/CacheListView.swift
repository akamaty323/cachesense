import SwiftUI
import CacheSenseCore

struct CacheListView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(SafetyLevel.allCases, id: \.self) { level in
                    let targets = targetsFor(level)
                    if !targets.isEmpty {
                        Section {
                            ForEach(targets) { target in
                                CacheRowView(target: target)
                            }
                        } header: {
                            SectionHeader(level: level)
                        }
                    }
                }
            }
        }
        .frame(height: 200)
    }

    private func targetsFor(_ level: SafetyLevel) -> [CacheTarget] {
        CacheTargets.all.filter { $0.level == level }
    }
}

struct SectionHeader: View {
    let level: SafetyLevel

    var body: some View {
        HStack {
            Circle()
                .fill(colorFor(level))
                .frame(width: 8, height: 8)
            Text(level.rawValue)
                .font(.caption)
                .fontWeight(.semibold)
            Spacer()
        }
        .padding(.horizontal)
        .padding(.vertical, 4)
        .background(.quaternary)
    }

    private func colorFor(_ level: SafetyLevel) -> Color {
        switch level {
        case .safe: return .green
        case .moderate: return .yellow
        case .caution: return .red
        }
    }
}

import SwiftUI

struct AboutTab: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "trash.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(.blue)

            Text("CacheSense")
                .font(.title)
                .fontWeight(.bold)

            Text("v0.1.0")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text("Transparent macOS Cache Cleaner")
                .font(.body)

            Divider()
                .frame(width: 200)

            VStack(spacing: 8) {
                Link("GitHub Repository", destination: URL(string: "https://github.com/akamaty323/cachesense")!)
                Link("Report an Issue", destination: URL(string: "https://github.com/akamaty323/cachesense/issues")!)
            }
            .font(.subheadline)

            Spacer()

            Text("MIT License")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

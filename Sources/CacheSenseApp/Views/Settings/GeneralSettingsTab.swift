import SwiftUI
import CacheSenseCore

struct GeneralSettingsTab: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        @Bindable var state = appState

        Form {
            Section("Notifications") {
                Toggle("Show notification after scan", isOn: $state.settings.showScanNotification)
                Toggle("Show notification after clean", isOn: $state.settings.showCleanNotification)
            }

            Section("Safety") {
                Picker("Default clean level", selection: $state.settings.defaultCleanLevel) {
                    Text("SAFE only").tag(SafetyLevel.safe)
                    Text("SAFE + MODERATE").tag(SafetyLevel.moderate)
                }
                Toggle("Require confirmation before clean", isOn: $state.settings.requireConfirmation)
            }
        }
        .formStyle(.grouped)
        .padding()
    }
}

import SwiftUI

struct SettingsScreen: View {
    let save: (CameraSettings) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var networkPrefix: String

    init(settings: CameraSettings, save: @escaping (CameraSettings) -> Void) {
        self.save = save
        _networkPrefix = State(initialValue: settings.networkPrefix)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Beginning of the name", text: $networkPrefix, prompt: Text(verbatim: defaultPrefix))
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    Button("Restore default") { networkPrefix = defaultPrefix }
                        .disabled(networkPrefix == defaultPrefix)
                } header: {
                    Text("Wi-Fi network")
                } footer: {
                    Text("The app joins a network whose name starts with this text, from 3 to 32 characters long.")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: saveAndDismiss).disabled(editedSettings == nil)
                }
            }
        }
    }

    private var defaultPrefix: String { CameraSettings.defaultNetworkPrefix }

    /// `nil` while the text is not a valid prefix.
    private var editedSettings: CameraSettings? { CameraSettings(networkPrefix: networkPrefix) }

    private func saveAndDismiss() {
        guard let editedSettings else { return }
        save(editedSettings)
        dismiss()
    }
}

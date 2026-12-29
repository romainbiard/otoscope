import SwiftUI

struct SettingsScreen: View {
    let save: (AppSettings) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var networkPrefix: String
    @State private var copiesToPhotos: Bool

    init(settings: AppSettings, save: @escaping (AppSettings) -> Void) {
        self.save = save
        _networkPrefix = State(initialValue: settings.networkPrefix)
        _copiesToPhotos = State(initialValue: settings.copiesToPhotos)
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
                Section {
                    Toggle("Copy to Photos", isOn: $copiesToPhotos)
                } footer: {
                    Text("When off, photos and videos stay in the gallery of the app. Deleting the app deletes them.")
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

    private var defaultPrefix: String { AppSettings.defaultNetworkPrefix }

    /// `nil` while the text is not a valid prefix.
    private var editedSettings: AppSettings? {
        AppSettings(networkPrefix: networkPrefix, copiesToPhotos: copiesToPhotos)
    }

    private func saveAndDismiss() {
        guard let editedSettings else { return }
        save(editedSettings)
        dismiss()
    }
}

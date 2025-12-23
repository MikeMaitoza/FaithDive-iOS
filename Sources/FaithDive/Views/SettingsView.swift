import SwiftUI

struct SettingsView: View {
    @AppStorage("isDarkMode") private var isDarkMode = false
    @AppStorage("defaultTranslation") private var defaultTranslation = "KJV"
    @AppStorage("fontSize") private var fontSize = 16.0

    var body: some View {
        NavigationView {
            Form {
                Section("Appearance") {
                    Toggle("Dark Mode", isOn: $isDarkMode)

                    Stepper("Font Size: \(Int(fontSize))pt", value: $fontSize, in: 12...24, step: 2)
                }

                Section("Bible") {
                    Picker("Default Translation", selection: $defaultTranslation) {
                        Text("King James Version (KJV)").tag("KJV")
                        Text("World English Bible (WEB)").tag("WEB")
                        Text("American Standard Version (ASV)").tag("ASV")
                    }
                }

                Section("Data") {
                    Button("Export Data") {
                        // TODO: Implement export
                    }

                    Button("Import Data") {
                        // TODO: Implement import
                    }
                }

                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }

                    Link("Privacy Policy", destination: URL(string: "https://example.com/privacy")!)
                    Link("Terms of Service", destination: URL(string: "https://example.com/terms")!)
                }
            }
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    SettingsView()
}

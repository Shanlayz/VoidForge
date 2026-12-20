import SwiftUI

struct SettingsView: View {
  @AppStorage("appearance") private var appearance = "system"
  @AppStorage("accent") private var accent = "default"
  @EnvironmentObject private var location: VoidLocationManager

  var body: some View {
    NavigationStack {
      Form {
        Section("Appearance") {
          Picker("Theme", selection: $appearance) {
            Text("System").tag("system")
            Text("Light").tag("light")
            Text("Dark").tag("dark")
          }
          Picker("Accent Color", selection: $accent) {
            ForEach(VoidAccent.allCases, id: \.self) { option in
              HStack {
                Circle().fill(option.color).frame(width: 14, height: 14)
                Text(option == .default ? "Default" : option.rawValue.capitalized)
              }
              .tag(option.rawValue)
            }
          }
          .onChange(of: accent) { _, value in
            VoidAppearanceStore.setAccent(VoidAccent(rawValue: value) ?? .default)
          }
        }

        Section("Weather") {
          Button("Update Location") {
            location.requestWhenNeeded()
          }
          Button("Sync Widgets") {
            Task {
              await VoidWeatherStore.refreshIfNeeded(force: true)
              VoidWeatherStore.synchronize()
            }
          }
        }

        Section("About") {
          LabeledContent("App", value: "Void Widgets")
          LabeledContent("Version", value: "1.0.0")
          LabeledContent("Widgets", value: "3")
        }
      }
      .navigationTitle("Settings")
    }
  }
}

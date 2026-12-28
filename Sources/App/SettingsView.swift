import SwiftUI

struct SettingsView: View {
  @AppStorage("appearance") private var appearance = "system"
  @AppStorage("accent") private var accent = "default"
  @EnvironmentObject private var location: VoidLocationManager
  @State private var isSyncing = false
  @State private var syncMessage = ""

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
          Button {
            guard !isSyncing else { return }
            isSyncing = true
            syncMessage = ""
            Task {
              let updated = await VoidWeatherStore.refreshIfNeeded(force: true)
              VoidWeatherStore.synchronize()
              syncMessage = updated ? "Weather and widgets updated." : "Couldn’t refresh. Using cached weather."
              isSyncing = false
            }
          } label: {
            if isSyncing {
              ProgressView()
            } else {
              Text("Sync Widgets")
            }
          }
          .disabled(isSyncing)

          if !syncMessage.isEmpty {
            Text(syncMessage)
              .font(.custom("SpaceGrotesk-Regular", size: 13))
              .foregroundStyle(.secondary)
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

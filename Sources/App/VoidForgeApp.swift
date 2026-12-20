import SwiftUI
import UIKit

@main
struct VoidForgeApp: App {
  @StateObject private var location = VoidLocationManager()
  @AppStorage("appearance") private var appearance = "system"

  var body: some Scene {
    WindowGroup {
      VoidRootView()
        .environmentObject(location)
        .preferredColorScheme(colorScheme)
        .task {
          await VoidWeatherStore.refreshIfNeeded()
          location.requestWhenNeeded()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in
          Task {
            await VoidWeatherStore.refreshIfNeeded()
          }
        }
    }
  }

  private var colorScheme: ColorScheme? {
    switch appearance {
    case "light": .light
    case "dark": .dark
    default: nil
    }
  }
}

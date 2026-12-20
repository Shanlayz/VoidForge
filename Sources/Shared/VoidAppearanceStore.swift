import Foundation
import WidgetKit

enum VoidAppearanceStore {
  private static let accentKey = "accent"

  static func selectedAccent() -> VoidAccent {
    guard let rawValue = VoidWeatherStore.defaults?.string(forKey: accentKey) else {
      return .default
    }
    return VoidAccent(rawValue: rawValue) ?? .default
  }

  static func setAccent(_ accent: VoidAccent) {
    VoidWeatherStore.defaults?.set(accent.rawValue, forKey: accentKey)
    VoidWeatherStore.defaults?.synchronize()
    WidgetCenter.shared.reloadAllTimelines()
  }
}

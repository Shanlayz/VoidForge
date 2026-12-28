import AppIntents
import SwiftUI
import WidgetKit

extension Color {
  init(voidHex: UInt64) {
    self.init(
      red: Double((voidHex >> 16) & 0xFF) / 255,
      green: Double((voidHex >> 8) & 0xFF) / 255,
      blue: Double(voidHex & 0xFF) / 255
    )
  }
}

enum VoidAccent: String, CaseIterable, AppEnum {
  case `default`
  case silver
  case cyan
  case amber
  case pink
  case indigo
  case purple
  case white
  case thisMonth
  case yellow
  case green
  case orange
  case blue

  static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "Accent Color")

  static var caseDisplayRepresentations: [VoidAccent: DisplayRepresentation] = [
    .default: DisplayRepresentation(title: "Default"),
    .silver: DisplayRepresentation(title: "Silver"),
    .cyan: DisplayRepresentation(title: "Cyan"),
    .amber: DisplayRepresentation(title: "Amber"),
    .pink: DisplayRepresentation(title: "Pink"),
    .indigo: DisplayRepresentation(title: "Indigo"),
    .purple: DisplayRepresentation(title: "Purple"),
    .white: DisplayRepresentation(title: "White"),
    .thisMonth: DisplayRepresentation(title: "This Month"),
    .yellow: DisplayRepresentation(title: "Yellow"),
    .green: DisplayRepresentation(title: "Green"),
    .orange: DisplayRepresentation(title: "Orange"),
    .blue: DisplayRepresentation(title: "Blue")
  ]

  var color: Color {
    switch self {
    case .default, .thisMonth: Color(voidHex: 0xEC493F)
    case .silver: Color(voidHex: 0xC7C7CC)
    case .cyan: Color(voidHex: 0x59C2D8)
    case .amber: Color(voidHex: 0xF2B84B)
    case .pink: Color(voidHex: 0xF27D9A)
    case .indigo: Color(voidHex: 0x7774D9)
    case .purple: Color(voidHex: 0xA77AD9)
    case .white: Color(voidHex: 0xFFFFFF)
    case .yellow: Color(voidHex: 0xE8D84E)
    case .green: Color(voidHex: 0x71C984)
    case .orange: Color(voidHex: 0xF19343)
    case .blue: Color(voidHex: 0x59A8D8)
    }
  }
}

struct VoidAppearanceIntent: WidgetConfigurationIntent {
  static var title: LocalizedStringResource = "Appearance"
  static var description: LocalizedStringResource = "Choose an accent color."

  @Parameter(title: "Accent Color", default: VoidAccent.default)
  var accent: VoidAccent

  func perform() async throws -> some IntentResult {
    .result()
  }
}

struct VoidPalette {
  let accent: Color
  let background = Color(voidHex: 0x191919)
  let pill = Color(voidHex: 0x262626)
  let card = Color(voidHex: 0x333333)
  let text = Color.white
  let muted = Color(voidHex: 0x9A9A9A)
  let soft = Color(voidHex: 0xD2D2D2)
  let faint = Color(voidHex: 0xA4A4A4)
  let black = Color.black
  let blue = Color(voidHex: 0x59A8D8)
  let orange = Color(voidHex: 0xF19343)

  init(accent: VoidAccent) {
    self.accent = accent.color
  }
}

enum VoidWidgetKind: String, CaseIterable, Identifiable, Sendable {
  case dotClock = "DotClock"
  case morseClock = "MorseClock"
  case modernWeatherCalendar = "ModernWeatherCalendar"

  var id: String { rawValue }

  var displayName: String {
    switch self {
    case .dotClock: "Dot Clock"
    case .morseClock: "Morse Clock"
    case .modernWeatherCalendar: "Modern Weather Calendar"
    }
  }

  var subtitle: String {
    switch self {
    case .dotClock: "A quiet dot-matrix clock"
    case .morseClock: "Time in dots and dashes"
    case .modernWeatherCalendar: "Time, weather, and this week"
    }
  }

  var category: String {
    switch self {
    case .dotClock, .morseClock: "Timekeepers"
    case .modernWeatherCalendar: "Calendars"
    }
  }

  var deepLinkURL: URL {
    URL(string: "voidwidgets://widget/\(rawValue)")!
  }

  init?(deepLink url: URL) {
    guard url.scheme == "voidwidgets", url.host == "widget" else { return nil }
    self.init(rawValue: url.lastPathComponent)
  }

  var canvas: CGSize {
    switch self {
    case .dotClock, .morseClock: CGSize(width: 158, height: 158)
    case .modernWeatherCalendar: CGSize(width: 338, height: 158)
    }
  }

  var families: [WidgetFamily] {
    switch self {
    case .dotClock, .morseClock: [.systemSmall]
    case .modernWeatherCalendar: [.systemMedium]
    }
  }
}

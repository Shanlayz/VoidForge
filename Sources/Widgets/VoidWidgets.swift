import AppIntents
import SwiftUI
import WidgetKit

@main
struct VoidWidgets: WidgetBundle {
  var body: some Widget {
    DotClockWidget()
    MorseClockWidget()
    ModernWeatherCalendarWidget()
  }
}

struct VoidTimelineProvider: AppIntentTimelineProvider {
  let kind: VoidWidgetKind

  func placeholder(in context: Context) -> VoidEntry {
    VoidEntry(date: Date(), kind: kind, configuration: resolved(VoidAppearanceIntent()))
  }

  func snapshot(for configuration: VoidAppearanceIntent, in context: Context) async -> VoidEntry {
    VoidEntry(date: Date(), kind: kind, configuration: resolved(configuration))
  }

  func timeline(for configuration: VoidAppearanceIntent, in context: Context) async -> Timeline<VoidEntry> {
    let configuration = resolved(configuration)
    await VoidWeatherStore.refreshIfNeeded()
    let calendar = Calendar.current
    let now = Date()
    let start = calendar.date(bySetting: .second, value: 0, of: now) ?? now
    let entries = (0...1440).map { index in
      VoidEntry(
        date: calendar.date(byAdding: .minute, value: index, to: start)!,
        kind: kind,
        configuration: configuration
      )
    }
    return Timeline(entries: entries, policy: .after(now.addingTimeInterval(1800)))
  }

  private func resolved(_ configuration: VoidAppearanceIntent) -> VoidAppearanceIntent {
    var resolved = configuration
    if resolved.accent == .default {
      resolved.accent = VoidAppearanceStore.selectedAccent()
    }
    return resolved
  }
}

struct DotClockWidget: Widget {
  var body: some WidgetConfiguration {
    AppIntentConfiguration(
      kind: VoidWidgetKind.dotClock.rawValue,
      intent: VoidAppearanceIntent.self,
      provider: VoidTimelineProvider(kind: .dotClock)
    ) { entry in
      VoidWidgetView(
        kind: entry.kind,
        date: entry.date,
        accent: entry.configuration.accent,
        weather: VoidWeatherStore.snapshot()
      )
      .widgetURL(VoidWidgetKind.dotClock.deepLinkURL)
    }
    .configurationDisplayName(VoidWidgetKind.dotClock.displayName)
    .description(VoidWidgetKind.dotClock.subtitle)
    .supportedFamilies(VoidWidgetKind.dotClock.families)
  }
}

struct MorseClockWidget: Widget {
  var body: some WidgetConfiguration {
    AppIntentConfiguration(
      kind: VoidWidgetKind.morseClock.rawValue,
      intent: VoidAppearanceIntent.self,
      provider: VoidTimelineProvider(kind: .morseClock)
    ) { entry in
      VoidWidgetView(
        kind: entry.kind,
        date: entry.date,
        accent: entry.configuration.accent,
        weather: VoidWeatherStore.snapshot()
      )
      .widgetURL(VoidWidgetKind.morseClock.deepLinkURL)
    }
    .configurationDisplayName(VoidWidgetKind.morseClock.displayName)
    .description(VoidWidgetKind.morseClock.subtitle)
    .supportedFamilies(VoidWidgetKind.morseClock.families)
  }
}

struct ModernWeatherCalendarWidget: Widget {
  var body: some WidgetConfiguration {
    AppIntentConfiguration(
      kind: VoidWidgetKind.modernWeatherCalendar.rawValue,
      intent: VoidAppearanceIntent.self,
      provider: VoidTimelineProvider(kind: .modernWeatherCalendar)
    ) { entry in
      VoidWidgetView(
        kind: entry.kind,
        date: entry.date,
        accent: entry.configuration.accent,
        weather: VoidWeatherStore.snapshot()
      )
      .widgetURL(VoidWidgetKind.modernWeatherCalendar.deepLinkURL)
    }
    .configurationDisplayName(VoidWidgetKind.modernWeatherCalendar.displayName)
    .description(VoidWidgetKind.modernWeatherCalendar.subtitle)
    .supportedFamilies(VoidWidgetKind.modernWeatherCalendar.families)
  }
}

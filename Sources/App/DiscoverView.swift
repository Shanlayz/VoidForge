import SwiftUI

struct DiscoverView: View {
  @AppStorage("accent") private var accent = "default"
  @State private var category = "All widgets"
  private let categories = ["All widgets", "Calendars", "Minimal", "Retro", "Timekeepers"]

  private var widgets: [VoidWidgetKind] {
    if category == "All widgets" {
      return VoidWidgetKind.allCases
    }
    if category == "Calendars" {
      return [.modernWeatherCalendar]
    }
    if category == "Timekeepers" {
      return [.dotClock, .morseClock]
    }
    return []
  }

  var body: some View {
    NavigationStack {
      TimelineView(.periodic(from: .now, by: 60)) { context in
        ScrollView {
          VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
              Text("Discover Widgets")
                .font(.custom("SpaceGrotesk-Bold", size: 32))
              Text("Customize your home screen.")
                .font(.custom("SpaceGrotesk-Regular", size: 15))
                .foregroundStyle(.secondary)
            }
            .padding(.top, 12)

            ScrollView(.horizontal, showsIndicators: false) {
              HStack(spacing: 8) {
                ForEach(categories, id: \.self) { item in
                  Button(item) {
                    category = item
                  }
                  .font(.custom("SpaceGrotesk-Bold", size: 12))
                  .padding(.horizontal, 13)
                  .padding(.vertical, 9)
                  .background(
                    category == item ? (VoidAccent(rawValue: accent) ?? .default).color : Color(uiColor: .secondarySystemBackground),
                    in: Capsule()
                  )
                  .foregroundStyle(category == item ? .white : .primary)
                }
              }
            }

            ForEach(widgets) { kind in
              VoidWidgetCard(kind: kind, date: context.date, accent: VoidAccent(rawValue: accent) ?? .default)
            }
          }
          .padding(16)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationBarHidden(true)
      }
    }
  }
}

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
                .accessibilityIdentifier("discover-title")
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
                  .frame(minHeight: 44)
                  .accessibilityIdentifier("category-\(item)")
                  .accessibilityValue(category == item ? "Selected" : "Not selected")
                  .accessibilityInputLabels([item, "\(item) category"])
                }
              }
            }

            ForEach(widgets) { kind in
              VoidWidgetCard(kind: kind, date: context.date, accent: VoidAccent(rawValue: accent) ?? .default)
            }

            if widgets.isEmpty {
              VStack(spacing: 8) {
                Image(systemName: "square.dashed")
                  .font(.system(size: 30))
                  .foregroundStyle(.secondary)
                  .accessibilityHidden(true)
                Text("No widgets here yet")
                  .font(.custom("SpaceGrotesk-Bold", size: 18))
                Text("Choose another category to see the current collection.")
                  .font(.custom("SpaceGrotesk-Regular", size: 13))
                  .foregroundStyle(.secondary)
                  .multilineTextAlignment(.center)
              }
              .frame(maxWidth: .infinity)
              .padding(.vertical, 48)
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

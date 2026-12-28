import SwiftUI

struct YourWidgetsView: View {
  @AppStorage("accent") private var accent = "default"
  @Binding var selected: VoidWidgetKind

  var body: some View {
    NavigationStack {
      TimelineView(.periodic(from: .now, by: 60)) { context in
        ScrollView {
          VStack(alignment: .leading, spacing: 22) {
            Text("Your Widgets")
              .font(.custom("SpaceGrotesk-Bold", size: 32))
              .padding(.top, 12)

            Picker("Widget", selection: $selected) {
              ForEach(VoidWidgetKind.allCases) { kind in
                Text(kind.displayName).tag(kind)
              }
            }
            .pickerStyle(.menu)
            .accessibilityIdentifier("widget-picker")

            VStack(alignment: .leading, spacing: 14) {
              Text("Preview and edit")
                .font(.custom("SpaceGrotesk-Bold", size: 18))
              VoidWidgetView(
                kind: selected,
                date: context.date,
                accent: VoidAccent(rawValue: accent) ?? .default,
                weather: VoidWeatherStore.snapshot()
              )
              .frame(maxWidth: selected.canvas.width)
              .aspectRatio(selected.canvas.width / selected.canvas.height, contentMode: .fit)
            }

            VStack(alignment: .leading, spacing: 12) {
              Text("Accent Color")
                .font(.custom("SpaceGrotesk-Bold", size: 18))
              LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                ForEach(VoidAccent.allCases, id: \.self) { option in
                  Button {
                    accent = option.rawValue
                    VoidAppearanceStore.setAccent(option)
                  } label: {
                    HStack(spacing: 7) {
                      Circle()
                        .fill(option.color)
                        .frame(width: 18, height: 18)
                        .overlay(Circle().stroke(.quaternary, lineWidth: 1))
                      Text(option == .default ? "Default" : option.rawValue.capitalized)
                        .font(.custom("SpaceGrotesk-Regular", size: 12))
                        .foregroundStyle(.primary)
                      if option.rawValue == accent {
                        Image(systemName: "checkmark")
                          .font(.system(size: 10, weight: .bold))
                      }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10)
                    .frame(minHeight: 44)
                    .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 10))
                    .accessibilityIdentifier("accent-\(option.rawValue)")
                  }
                  .buttonStyle(.plain)
                }
              }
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

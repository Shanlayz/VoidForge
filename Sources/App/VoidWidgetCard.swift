import SwiftUI

struct VoidWidgetCard: View {
  let kind: VoidWidgetKind
  let date: Date
  let accent: VoidAccent

  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      VoidWidgetView(
        kind: kind,
        date: date,
        accent: accent,
        weather: VoidWeatherStore.snapshot()
      )
      .frame(maxWidth: kind.canvas.width)
      .aspectRatio(kind.canvas.width / kind.canvas.height, contentMode: .fit)

      VStack(alignment: .leading, spacing: 4) {
        Text(kind.displayName)
          .font(.custom("SpaceGrotesk-Bold", size: 18))
        Text(kind.subtitle)
          .font(.custom("SpaceGrotesk-Regular", size: 13))
          .foregroundStyle(.secondary)
      }
    }
    .padding(16)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 18))
  }
}

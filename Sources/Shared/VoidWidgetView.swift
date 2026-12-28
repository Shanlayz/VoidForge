import SwiftUI
import WidgetKit

struct VoidWidgetView: View {
  let kind: VoidWidgetKind
  let date: Date
  let accent: VoidAccent
  let weather: VoidWeatherSnapshot

  private var palette: VoidPalette {
    VoidPalette(accent: accent)
  }

  var body: some View {
    GeometryReader { geometry in
      let canvas = kind.canvas
      let scale = min(geometry.size.width / canvas.width, geometry.size.height / canvas.height)
      ZStack(alignment: .topLeading) {
        palette.background
        content
          .frame(width: canvas.width, height: canvas.height)
          .scaleEffect(scale, anchor: .topLeading)
          .frame(width: geometry.size.width, height: geometry.size.height, alignment: .topLeading)
      }
    }
    .containerBackground(palette.background, for: .widget)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(accessibilitySummary)
  }

  private var accessibilitySummary: String {
    let time = "\(VoidTime.hour(date)):\(VoidTime.minutes(date)) \(VoidTime.period(date, uppercase: true))"
    switch kind {
    case .dotClock:
      return "\(VoidTime.weekday(date)), \(time), DATE \(VoidTime.day(date)), MONTH \(VoidTime.month(date))"
    case .morseClock:
      return "Morse Clock, \(time), \(VoidTime.shortDate(date))"
    case .modernWeatherCalendar:
      return "\(time), \(weather.condition), \(Int(weather.temperature.rounded())) degrees Celsius, \(weather.locationName)"
    }
  }

  @ViewBuilder
  private var content: some View {
    switch kind {
    case .dotClock:
      VoidDotClockCanvas(date: date, palette: palette)
    case .morseClock:
      VoidMorseClockCanvas(date: date, palette: palette)
    case .modernWeatherCalendar:
      VoidModernWeatherCanvas(date: date, weather: weather, palette: palette)
    }
  }
}

private func voidFont(_ size: CGFloat) -> Font {
  .custom("NDOT47inspiredbyNOTHING", size: size)
}

private func voidFittedFont(_ text: String, base: CGFloat, maxWidth: CGFloat) -> Font {
  let estimatedWidth = CGFloat(text.count) * base * 0.58
  let scale = min(1, maxWidth / max(estimatedWidth, maxWidth))
  return voidFont(max(4.5, base * scale))
}

private struct VoidDotClockCanvas: View {
  let date: Date
  let palette: VoidPalette

  var body: some View {
    Canvas { context, _ in
      context.fill(Path(CGRect(x: 0, y: 0, width: 158, height: 158)), with: .color(palette.background))
      context.draw(
        Text(VoidTime.weekday(date)).font(voidFont(13)).foregroundColor(palette.text),
        at: CGPoint(x: 16.333, y: 18),
        anchor: .topLeading
      )
      context.draw(
        Text("\(VoidTime.hour(date)):\(VoidTime.minutes(date))\(VoidTime.period(date))")
          .font(voidFont(23)).foregroundColor(palette.text),
        at: CGPoint(x: 16.333, y: 39),
        anchor: .topLeading
      )

      for rect in [CGRect(x: 16, y: 78.667, width: 50, height: 50), CGRect(x: 92, y: 78.667, width: 50, height: 50)] {
        context.fill(Path(roundedRect: rect, cornerRadius: 16.333), with: .color(palette.card))
      }

      context.draw(
        Text(VoidTime.day(date)).font(voidFont(18)).foregroundColor(palette.text),
        at: CGPoint(x: 41, y: 103.667),
        anchor: .center
      )
      context.draw(
        Text(VoidTime.month(date)).font(voidFont(18)).foregroundColor(palette.text),
        at: CGPoint(x: 117, y: 103.667),
        anchor: .center
      )
      context.draw(
        Text("DATE").font(voidFont(6)).foregroundColor(palette.text),
        at: CGPoint(x: 30.333, y: 135),
        anchor: .topLeading
      )
      context.draw(
        Text("MONTH").font(voidFont(6)).foregroundColor(palette.text),
        at: CGPoint(x: 103.333, y: 135),
        anchor: .topLeading
      )
    }
  }
}

private struct VoidMorseClockCanvas: View {
  let date: Date
  let palette: VoidPalette

  var body: some View {
    Canvas { context, _ in
      context.fill(Path(CGRect(x: 0, y: 0, width: 158, height: 158)), with: .color(Color.black))
      context.fill(
        Path(roundedRect: CGRect(x: 0, y: 0, width: 158, height: 158), cornerRadius: 19),
        with: .color(palette.background)
      )
      context.draw(
        Text("MORSE").font(voidFont(6)).foregroundColor(palette.faint),
        at: CGPoint(x: 10, y: 11),
        anchor: .topLeading
      )
      context.draw(
        Text("\(VoidTime.hour(date)):\(VoidTime.minutes(date))")
          .font(voidFont(22)).foregroundColor(palette.text),
        at: CGPoint(x: 10.333, y: 30),
        anchor: .topLeading
      )
      context.draw(
        Text(VoidTime.period(date, uppercase: true)).font(voidFont(7)).foregroundColor(palette.soft),
        at: CGPoint(x: 81.333, y: 43),
        anchor: .topLeading
      )
      context.draw(
        Text(VoidTime.shortDate(date)).font(voidFont(8)).foregroundColor(palette.soft),
        at: CGPoint(x: 10, y: 65),
        anchor: .topLeading
      )

      let rows = VoidTime.morse(VoidTime.hour24(date)) + VoidTime.morse(VoidTime.minute(date))
      for (row, pattern) in rows.enumerated() {
        var x = CGFloat(10.333)
        let y = 83.333 + CGFloat(row) * 6
        for symbol in pattern {
          if symbol == "." {
            context.fill(
              Path(ellipseIn: CGRect(x: x, y: y, width: 3.333, height: 3.333)),
              with: .color(palette.accent)
            )
            x += 6
          } else {
            context.fill(
              Path(roundedRect: CGRect(x: x, y: y, width: 11.333, height: 4), cornerRadius: 0.7),
              with: .color(palette.text)
            )
            x += 14
          }
        }
      }

      let bolt = Path { path in
        path.move(to: CGPoint(x: 143, y: 59))
        path.addLine(to: CGPoint(x: 140.5, y: 64))
        path.addLine(to: CGPoint(x: 142.5, y: 64))
        path.addLine(to: CGPoint(x: 141, y: 69))
        path.addLine(to: CGPoint(x: 146, y: 62.5))
        path.addLine(to: CGPoint(x: 143.5, y: 62.5))
        path.closeSubpath()
      }
      context.fill(bolt, with: .color(palette.faint))

      for index in 0..<5 {
        context.fill(
          Path(ellipseIn: CGRect(x: 142.667, y: 71.667 + CGFloat(index) * 6, width: 3.333, height: 3.333)),
          with: .color(palette.accent)
        )
      }

      drawEvent(context: context, color: palette.blue, title: "TEAM MEETING", y: 124.333)
      drawEvent(context: context, color: palette.orange, title: "LUNCH BREAK", y: 135.667)
    }
  }

  private func drawEvent(context: GraphicsContext, color: Color, title: String, y: CGFloat) {
    context.fill(Path(ellipseIn: CGRect(x: 10.333, y: y, width: 3, height: 3)), with: .color(color))
    context.draw(
      Text(title).font(voidFont(5.5)).foregroundColor(palette.text),
      at: CGPoint(x: 18.333, y: y - 0.5),
      anchor: .topLeading
    )
  }
}

private struct VoidModernWeatherCanvas: View {
  let date: Date
  let weather: VoidWeatherSnapshot
  let palette: VoidPalette

  var body: some View {
    Canvas { context, _ in
      context.fill(Path(CGRect(x: 0, y: 0, width: 338, height: 158)), with: .color(palette.background))
      context.fill(
        Path(roundedRect: CGRect(x: 12, y: 14, width: 122, height: 52), cornerRadius: 26),
        with: .color(palette.pill)
      )
      context.fill(
        Path(roundedRect: CGRect(x: 142.667, y: 14, width: 183, height: 52), cornerRadius: 26),
        with: .color(Color.white)
      )

      context.draw(
        Text("\(VoidTime.hour(date)):").font(voidFont(20)).foregroundColor(palette.text),
        at: CGPoint(x: 30.667, y: 29),
        anchor: .topLeading
      )
      context.draw(
        Text(VoidTime.minutes(date)).font(voidFont(20)).foregroundColor(palette.accent),
        at: CGPoint(x: 69, y: 29),
        anchor: .topLeading
      )
      context.draw(
        Text(VoidTime.period(date, uppercase: true)).font(voidFont(8)).foregroundColor(palette.accent),
        at: CGPoint(x: 100.333, y: 38),
        anchor: .topLeading
      )

      drawCloud(context: context, x: 166.333, y: 32, color: .black)
      context.draw(
        Text("\(Int(weather.temperature.rounded()))°C")
          .font(voidFont(17)).foregroundColor(.black),
        at: CGPoint(x: 191, y: 30),
        anchor: .topLeading
      )
      context.draw(
        Text(weather.compactCondition)
          .font(voidFittedFont(weather.compactCondition, base: 8, maxWidth: 80))
          .foregroundColor(.black),
        at: CGPoint(x: 242.667, y: 27),
        anchor: .topLeading
      )
      context.draw(
        Text("H \(Int(weather.high.rounded()))°C  L \(Int(weather.low.rounded()))°C")
          .font(voidFittedFont("H \(Int(weather.high.rounded()))°C  L \(Int(weather.low.rounded()))°C", base: 6.5, maxWidth: 82))
          .foregroundColor(.black),
        at: CGPoint(x: 241.667, y: 43),
        anchor: .topLeading
      )

      let week = VoidTime.week(containing: date)
      for (index, day) in week.enumerated() {
        let centerX = 34 + CGFloat(index) * 45
        let isToday = Calendar.current.isDateInToday(day)
        context.draw(
          Text(VoidTime.shortWeekday(day)).font(voidFont(5.5)).foregroundColor(palette.muted),
          at: CGPoint(x: centerX, y: 82),
          anchor: .center
        )
        if isToday {
          context.fill(
            Path(ellipseIn: CGRect(x: centerX - 18, y: 97.833, width: 36, height: 36)),
            with: .color(palette.pill)
          )
        }
        context.draw(
          Text(VoidTime.day(day)).font(voidFont(10)).foregroundColor(palette.text),
          at: CGPoint(x: centerX, y: 116),
          anchor: .center
        )
        if isToday {
          context.fill(
            Path(roundedRect: CGRect(x: centerX - 7.667, y: 142, width: 15.333, height: 2), cornerRadius: 1),
            with: .color(palette.accent)
          )
        }
      }
    }
  }

  private func drawCloud(context: GraphicsContext, x: CGFloat, y: CGFloat, color: Color) {
    let rows = [
      "0011100",
      "0111110",
      "1111111",
      "0111111"
    ]
    for (row, pattern) in rows.enumerated() {
      for (column, symbol) in pattern.enumerated() where symbol == "1" {
        context.fill(
          Path(ellipseIn: CGRect(
            x: x + CGFloat(column) * 2.4,
            y: y + CGFloat(row) * 2.4,
            width: 2,
            height: 2
          )),
          with: .color(color)
        )
      }
    }
  }
}

import Foundation
import WidgetKit

struct VoidEntry: TimelineEntry, Sendable {
  let date: Date
  let kind: VoidWidgetKind
  let configuration: VoidAppearanceIntent
}

enum VoidTime {
  static let weekdayLong: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateFormat = "EEEE"
    return formatter
  }()

  static let weekdayShort: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateFormat = "EEE"
    return formatter
  }()

  static func hour(_ date: Date) -> String {
    let hour = Calendar.current.component(.hour, from: date) % 12
    return String(format: "%02d", hour == 0 ? 12 : hour)
  }

  static func hour24(_ date: Date) -> Int {
    Calendar.current.component(.hour, from: date)
  }

  static func minutes(_ date: Date) -> String {
    String(format: "%02d", Calendar.current.component(.minute, from: date))
  }

  static func minute(_ date: Date) -> Int {
    Calendar.current.component(.minute, from: date)
  }

  static func period(_ date: Date, uppercase: Bool = false) -> String {
    let value = Calendar.current.component(.hour, from: date) >= 12 ? "pm" : "am"
    return uppercase ? value.uppercased() : value
  }

  static func weekday(_ date: Date) -> String {
    weekdayLong.string(from: date).uppercased()
  }

  static func shortWeekday(_ date: Date) -> String {
    weekdayShort.string(from: date).uppercased()
  }

  static func day(_ date: Date) -> String {
    String(Calendar.current.component(.day, from: date))
  }

  static func month(_ date: Date) -> String {
    String(Calendar.current.component(.month, from: date))
  }

  static func shortDate(_ date: Date) -> String {
    "\(shortWeekday(date)) \(day(date)).\(month(date))"
  }

  static func week(containing date: Date) -> [Date] {
    let calendar = Calendar.current
    let daysFromMonday = (calendar.component(.weekday, from: date) + 5) % 7
    let start = calendar.date(byAdding: .day, value: -daysFromMonday, to: date)!
    return (0..<7).map { calendar.date(byAdding: .day, value: $0, to: start)! }
  }

  static func morse(_ value: Int) -> [String] {
    let patterns = ["-----", ".----", "..---", "...--", "....-", ".....", "-....", "--...", "---..", "----."]
    return String(format: "%02d", value).compactMap { character in
      guard let index = Int(String(character)) else { return nil }
      return patterns[index]
    }
  }
}

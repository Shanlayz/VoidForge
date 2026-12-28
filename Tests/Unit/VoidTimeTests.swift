import XCTest
@testable import VoidForge

final class VoidTimeTests: XCTestCase {
  func testTwelveHourFormattingHandlesMidnightAndNoon() {
    let calendar = Calendar.current
    let midnight = calendar.date(from: DateComponents(year: 2026, month: 12, day: 20, hour: 0, minute: 5))!
    let noon = calendar.date(from: DateComponents(year: 2026, month: 12, day: 20, hour: 12, minute: 7))!
    XCTAssertEqual(VoidTime.hour(midnight), "12")
    XCTAssertEqual(VoidTime.period(midnight), "am")
    XCTAssertEqual(VoidTime.hour(noon), "12")
    XCTAssertEqual(VoidTime.period(noon, uppercase: true), "PM")
  }

  func testWeekStartsMondayAndContainsSevenDays() {
    let date = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 20))!
    let week = VoidTime.week(containing: date)
    XCTAssertEqual(week.count, 7)
    XCTAssertEqual(VoidTime.shortWeekday(week[0]), "MON")
    XCTAssertEqual(VoidTime.shortWeekday(week[6]), "SUN")
    XCTAssertTrue(Calendar.current.isDate(week[6], inSameDayAs: date))
  }

  func testMorseUsesTwoDigitsForHoursAndMinutes() {
    XCTAssertEqual(VoidTime.morse(2), ["-----", "..---"])
    XCTAssertEqual(VoidTime.morse(7), ["-----", "--..."])
    XCTAssertEqual(VoidTime.morse(37).count, 2)
  }

  func testReferenceCanvasSizes() {
    XCTAssertEqual(VoidWidgetKind.dotClock.canvas, CGSize(width: 158, height: 158))
    XCTAssertEqual(VoidWidgetKind.morseClock.canvas, CGSize(width: 158, height: 158))
    XCTAssertEqual(VoidWidgetKind.modernWeatherCalendar.canvas, CGSize(width: 338, height: 158))
  }

  func testWeatherConditionMapping() {
    XCTAssertEqual(VoidWeatherSnapshot.fallback.condition, "Partly cloudy")
  }

  func testWidgetDeepLinksResolveToTheirOriginalKind() {
    for kind in VoidWidgetKind.allCases {
      XCTAssertEqual(VoidWidgetKind(deepLink: kind.deepLinkURL), kind)
    }
    XCTAssertNil(VoidWidgetKind(deepLink: URL(string: "https://example.com")!))
  }

  func testCompactWeatherConditionsStayReadable() {
    XCTAssertEqual(weather(code: 2).compactCondition, "P. cloudy")
    XCTAssertEqual(weather(code: 56).compactCondition, "Frz drizzle")
    XCTAssertEqual(weather(code: 67).compactCondition, "Frz rain")
    XCTAssertEqual(weather(code: 95).compactCondition, "T-storm")
  }

  private func weather(code: Int) -> VoidWeatherSnapshot {
    VoidWeatherSnapshot(
      locationName: "Test",
      latitude: 0,
      longitude: 0,
      temperature: 20,
      high: 22,
      low: 18,
      weatherCode: code,
      fetchedAt: .distantPast
    )
  }
}

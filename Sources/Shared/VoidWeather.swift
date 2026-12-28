import Foundation
import WidgetKit

struct VoidWeatherSnapshot: Codable, Sendable {
  let locationName: String
  let latitude: Double
  let longitude: Double
  let temperature: Double
  let high: Double
  let low: Double
  let weatherCode: Int
  let fetchedAt: Date

  static let fallback = VoidWeatherSnapshot(
    locationName: "Kuala Lumpur",
    latitude: 3.139,
    longitude: 101.6869,
    temperature: 26,
    high: 29,
    low: 24,
    weatherCode: 2,
    fetchedAt: .distantPast
  )

  var condition: String {
    switch weatherCode {
    case 0: "Clear"
    case 1: "Mostly clear"
    case 2: "Partly cloudy"
    case 3: "Overcast"
    case 45, 48: "Fog"
    case 51, 53, 55: "Drizzle"
    case 56, 57: "Freezing drizzle"
    case 61, 63, 65: "Rain"
    case 66, 67: "Freezing rain"
    case 71, 73, 75, 77: "Snow"
    case 80, 81, 82: "Showers"
    case 85, 86: "Snow showers"
    case 95: "Thunderstorm"
    case 96, 99: "Hail"
    default: "Unknown"
    }
  }

  var compactCondition: String {
    switch weatherCode {
    case 2: "P. cloudy"
    case 56, 57: "Frz drizzle"
    case 66, 67: "Frz rain"
    case 95: "T-storm"
    default: condition
    }
  }
}

private struct VoidOpenMeteoResponse: Decodable, Sendable {
  struct Current: Decodable, Sendable {
    let temperature: Double
    let weatherCode: Int

    enum CodingKeys: String, CodingKey {
      case temperature = "temperature_2m"
      case weatherCode = "weather_code"
    }
  }

  struct Daily: Decodable, Sendable {
    let high: [Double]
    let low: [Double]

    enum CodingKeys: String, CodingKey {
      case high = "temperature_2m_max"
      case low = "temperature_2m_min"
    }
  }

  let current: Current
  let daily: Daily
}

struct VoidWeatherClient: Sendable {
  let session: URLSession

  func refresh(basedOn current: VoidWeatherSnapshot) async -> VoidWeatherSnapshot? {
    var components = URLComponents(string: "https://api.open-meteo.com/v1/forecast")
    components?.queryItems = [
      URLQueryItem(name: "latitude", value: String(current.latitude)),
      URLQueryItem(name: "longitude", value: String(current.longitude)),
      URLQueryItem(name: "current", value: "temperature_2m,weather_code"),
      URLQueryItem(name: "daily", value: "temperature_2m_max,temperature_2m_min"),
      URLQueryItem(name: "timezone", value: "auto"),
      URLQueryItem(name: "forecast_days", value: "1")
    ]
    guard let url = components?.url else { return nil }
    var request = URLRequest(url: url)
    request.timeoutInterval = 15
    request.cachePolicy = .reloadIgnoringLocalCacheData

    guard let (data, response) = try? await session.data(for: request),
          let httpResponse = response as? HTTPURLResponse,
          (200...299).contains(httpResponse.statusCode),
          let weather = try? JSONDecoder().decode(VoidOpenMeteoResponse.self, from: data),
          let high = weather.daily.high.first,
          let low = weather.daily.low.first,
          weather.current.temperature.isFinite,
          high.isFinite,
          low.isFinite else {
      return nil
    }

    return VoidWeatherSnapshot(
      locationName: current.locationName,
      latitude: current.latitude,
      longitude: current.longitude,
      temperature: weather.current.temperature,
      high: high,
      low: low,
      weatherCode: weather.current.weatherCode,
      fetchedAt: Date()
    )
  }
}

enum VoidWeatherStore {
  static let groupIdentifier = "group.com.mikhhakimisteam.widgetem.VH2NSXU4HM"
  private static let weatherKey = "weather"

  static var defaults: UserDefaults? {
    UserDefaults(suiteName: groupIdentifier)
  }

  static func snapshot() -> VoidWeatherSnapshot {
    guard let data = defaults?.data(forKey: weatherKey),
          let snapshot = try? JSONDecoder().decode(VoidWeatherSnapshot.self, from: data) else {
      return .fallback
    }
    return snapshot
  }

  static func save(_ snapshot: VoidWeatherSnapshot) {
    guard let data = try? JSONEncoder().encode(snapshot) else { return }
    defaults?.set(data, forKey: weatherKey)
    defaults?.synchronize()
  }

  static func updateLocation(latitude: Double, longitude: Double, name: String) async {
    let current = snapshot()
    let updated = VoidWeatherSnapshot(
      locationName: name,
      latitude: latitude,
      longitude: longitude,
      temperature: current.temperature,
      high: current.high,
      low: current.low,
      weatherCode: current.weatherCode,
      fetchedAt: .distantPast
    )
    save(updated)
    await refreshIfNeeded(force: true)
  }

  @discardableResult
  static func refreshIfNeeded(force: Bool = false, session: URLSession = .shared) async -> Bool {
    let current = snapshot()
    if !force && Date().timeIntervalSince(current.fetchedAt) < 1800 { return true }
    guard let updated = await VoidWeatherClient(session: session).refresh(basedOn: current) else {
      return false
    }
    save(updated)
    WidgetCenter.shared.reloadAllTimelines()
    return true
  }

  static func synchronize() {
    defaults?.synchronize()
    WidgetCenter.shared.reloadAllTimelines()
  }
}

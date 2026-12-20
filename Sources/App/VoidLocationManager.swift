import CoreLocation
import Foundation

@MainActor
final class VoidLocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
  private let manager = CLLocationManager()
  private let geocoder = CLGeocoder()

  override init() {
    super.init()
    manager.delegate = self
    manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
  }

  func requestWhenNeeded() {
    switch manager.authorizationStatus {
    case .notDetermined:
      manager.requestWhenInUseAuthorization()
    case .authorizedAlways, .authorizedWhenInUse:
      manager.requestLocation()
    default:
      break
    }
  }

  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    if manager.authorizationStatus == .authorizedAlways || manager.authorizationStatus == .authorizedWhenInUse {
      manager.requestLocation()
    }
  }

  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    guard let location = locations.last else { return }
    let latitude = location.coordinate.latitude
    let longitude = location.coordinate.longitude
    geocoder.reverseGeocodeLocation(location) { places, _ in
      let name = places?.first?.locality ?? places?.first?.administrativeArea ?? "Current location"
      Task {
        await VoidWeatherStore.updateLocation(latitude: latitude, longitude: longitude, name: name)
      }
    }
  }

  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {}
}

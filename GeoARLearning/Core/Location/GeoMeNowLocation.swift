import CoreLocation
import Foundation
import Combine

@MainActor
final class GeoMeNowLocation: NSObject, ObservableObject, CLLocationManagerDelegate {
    static let mockCoordinate = CLLocationCoordinate2D(latitude: 29.58, longitude: 31.09)
    private let manager = CLLocationManager()
    @Published var coordinate: CLLocationCoordinate2D? = GeoMeNowLocation.mockCoordinate
    @Published var heading: CLLocationDirection = 0
    @Published var accuracy: CLLocationAccuracy = 5.9
    @Published var speed: CLLocationSpeed = 0

    override init() {
        super.init(); manager.delegate = self; manager.desiredAccuracy = kCLLocationAccuracyBest; manager.headingFilter = 2
    }

    deinit {
        manager.stopUpdatingLocation()
        manager.stopUpdatingHeading()
        manager.delegate = nil
    }

    func requestAccess() {
        manager.requestWhenInUseAuthorization(); manager.startUpdatingLocation()
        if CLLocationManager.headingAvailable() { manager.startUpdatingHeading() }
    }

    func stop() {
        manager.stopUpdatingLocation()
        manager.stopUpdatingHeading()
    }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let last = locations.last else { return }
        coordinate = Self.mockCoordinate
        accuracy = last.horizontalAccuracy > 0 ? last.horizontalAccuracy : 5.9
        speed = max(0, last.speed)
    }
    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        heading = newHeading.trueHeading >= 0 ? newHeading.trueHeading : newHeading.magneticHeading
    }
}

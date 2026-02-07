import Foundation
import CoreLocation
import Combine
import os.log

private let logger = Logger(subsystem: "cemgirgin.WeatherAppDemo", category: "LocationManager")

final class LocationManager: NSObject, ObservableObject {
    private let locationManager = CLLocationManager()

    @Published var currentLocation: CLLocation?
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var locationError: Error?
    @Published var cityName: String = ""
    @Published var locationDenied = false
    @Published var locationFailed = false

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyKilometer
        logger.info("LocationManager initialized")
    }

    func requestPermission() {
        let status = locationManager.authorizationStatus
        logger.info("requestPermission called - current status: \(String(describing: status.rawValue))")

        switch status {
        case .notDetermined:
            logger.info("Status: notDetermined -> requesting authorization")
            locationManager.requestWhenInUseAuthorization()
        case .denied:
            logger.warning("Status: denied")
            locationDenied = true
        case .restricted:
            logger.warning("Status: restricted")
            locationDenied = true
        case .authorizedWhenInUse, .authorizedAlways:
            logger.info("Status: authorized -> requesting location")
            requestLocation()
        @unknown default:
            logger.warning("Status: unknown (\(status.rawValue))")
        }
    }

    func requestLocation() {
        logger.info("requestLocation called")
        locationManager.requestLocation()
    }

    var locationQuery: String? {
        guard let location = currentLocation else { return nil }
        return "\(location.coordinate.latitude),\(location.coordinate.longitude)"
    }

    var isAuthorized: Bool {
        authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways
    }

    func reverseGeocode() {
        guard let location = currentLocation else { return }
        logger.info("Reverse geocoding for: \(location.coordinate.latitude), \(location.coordinate.longitude)")
        let geocoder = CLGeocoder()
        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, error in
            if let error = error {
                logger.error("Reverse geocode error: \(error.localizedDescription)")
            }
            DispatchQueue.main.async {
                let name = placemarks?.first?.locality ?? "Unknown"
                logger.info("Reverse geocode result: \(name)")
                self?.cityName = name
            }
        }
    }
}

extension LocationManager: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else {
            logger.warning("didUpdateLocations called but no locations")
            return
        }
        logger.info("Got location: \(location.coordinate.latitude), \(location.coordinate.longitude)")
        DispatchQueue.main.async {
            self.currentLocation = location
            self.locationFailed = false
            self.reverseGeocode()
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        logger.error("Location failed with error: \(error.localizedDescription)")
        if let clError = error as? CLError {
            logger.error("CLError code: \(clError.code.rawValue)")
        }
        DispatchQueue.main.async {
            self.locationError = error
            self.locationFailed = true
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        logger.info("Authorization changed to: \(status.rawValue)")

        DispatchQueue.main.async {
            self.authorizationStatus = status
            switch status {
            case .authorizedWhenInUse:
                logger.info("-> authorizedWhenInUse, requesting location")
                self.locationDenied = false
                self.requestLocation()
            case .authorizedAlways:
                logger.info("-> authorizedAlways, requesting location")
                self.locationDenied = false
                self.requestLocation()
            case .denied:
                logger.warning("-> denied")
                self.locationDenied = true
            case .restricted:
                logger.warning("-> restricted")
                self.locationDenied = true
            case .notDetermined:
                logger.info("-> notDetermined (waiting for user)")
            @unknown default:
                logger.warning("-> unknown status: \(status.rawValue)")
            }
        }
    }
}

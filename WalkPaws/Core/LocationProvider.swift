import CoreLocation
import Observation

/// Pide la ubicación solo cuando el usuario usa "Cerca de mí".
@Observable
final class LocationProvider: NSObject, CLLocationManagerDelegate
{
    private(set) var location: CLLocation?
    private(set) var isDenied = false
    
    @ObservationIgnored private let manager = CLLocationManager()
    
    override init()
    {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }
    
    func request()
    {
        switch manager.authorizationStatus
        {
        case .notDetermined: manager.requestWhenInUseAuthorization()
        case .authorizedAlways, .authorizedWhenInUse: isDenied = false; manager.requestLocation()
        default: isDenied = true
        }
    }
    
    func distance(to shelter: Shelter) -> CLLocationDistance?
    {
        guard let location, let latitude = shelter.latitude, let longitude = shelter.longitude else { return nil }
        
        return location.distance(from: CLLocation(latitude: latitude, longitude: longitude))
    }
    
    // MARK: - CLLocationManagerDelegate
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager)
    {
        switch manager.authorizationStatus
        {
        case .authorizedAlways, .authorizedWhenInUse: isDenied = false; manager.requestLocation()
        case .denied, .restricted: isDenied = true
        default: break
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation])
    {
        location = locations.last
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error)
    {
        print("ERROR LOCATION:", error)
    }
}

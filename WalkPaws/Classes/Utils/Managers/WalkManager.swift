import CoreLocation
import Foundation
import Observation

/// Paseo en curso: sigue la ubicación, suma los kilómetros y habla con Supabase.
@MainActor
@Observable
final class WalkManager: NSObject, CLLocationManagerDelegate
{
    struct Summary
    {
        let walk: Walk
        let dog: Dog
        let shelter: Shelter
        let route: [CLLocationCoordinate2D]
        /// La alerta para publicarlo sale una sola vez.
        var offersPost = true
    }
    
    /// Copia en el móvil por si la app se cierra a mitad de paseo.
    private struct Progress: Codable
    {
        let walkId: UUID
        let meters: Double
        let route: [[Double]]
    }
    
    private(set) static var shared = WalkManager()
    static func reset() { shared = WalkManager() }
    
    private(set) var active: ActiveWalk?
    private(set) var meters = 0.0
    private(set) var route: [CLLocationCoordinate2D] = []
    private(set) var location: CLLocation?
    private(set) var isDenied = false
    private(set) var isImprecise = false
    private(set) var isBusy = false
    var summary: Summary?
    var alert: AppAlert?
    
    @ObservationIgnored private let manager = CLLocationManager()
    @ObservationIgnored private var lastPoint: CLLocation?
    @ObservationIgnored private var watchers = 0
    
    override init()
    {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = 5
        manager.activityType = .fitness
        manager.pausesLocationUpdatesAutomatically = false
    }
    
    // MARK: - Distance
    func distance(to shelter: Shelter) -> CLLocationDistance?
    {
        guard let location, let latitude = shelter.latitude, let longitude = shelter.longitude else { return nil }
        
        return location.distance(from: CLLocation(latitude: latitude, longitude: longitude))
    }
    
    func isNear(_ shelter: Shelter) -> Bool
    {
        distance(to: shelter).map { $0 <= Constants.walkRadius } ?? false
    }
    
    // MARK: - Location
    /// Las pantallas que necesitan la ubicación la piden al aparecer y la sueltan al irse.
    func watch()
    {
        watchers += 1
        startUpdates()
    }
    
    func unwatch()
    {
        watchers = max(0, watchers - 1)
        if watchers == 0, active == nil { manager.stopUpdatingLocation() }
    }
    
    private func startUpdates()
    {
        switch manager.authorizationStatus
        {
        case .notDetermined: manager.requestWhenInUseAuthorization()
        case .authorizedAlways, .authorizedWhenInUse:
            isDenied = false
            isImprecise = manager.accuracyAuthorization == .reducedAccuracy
            // Con el móvil bloqueado el paseo sigue contando.
            manager.allowsBackgroundLocationUpdates = active != nil
            manager.startUpdatingLocation()
        default: isDenied = true
        }
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager)
    {
        if manager.authorizationStatus != .notDetermined, watchers > 0 || active != nil { startUpdates() }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation])
    {
        // Se descartan las posiciones viejas o poco fiables.
        for point in locations where point.horizontalAccuracy >= 0 && point.horizontalAccuracy <= 50 && abs(point.timestamp.timeIntervalSinceNow) < 15
        {
            location = point
            if active != nil { add(point) }
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error)
    {
    }
    
    private func add(_ point: CLLocation)
    {
        if let lastPoint
        {
            let distance = point.distance(from: lastPoint)
            let seconds = point.timestamp.timeIntervalSince(lastPoint.timestamp)
            
            // Menos de 5 m es ruido del GPS. A más de 7 m/s no se está paseando a un perro.
            guard distance >= 5, seconds > 0 else { return }
            if distance / seconds <= 7 { meters += distance }
        }
        
        lastPoint = point
        route.append(point.coordinate)
        saveProgress()
    }
    
    // MARK: - Walk
    /// Recupera el paseo si la app se cerró sin terminarlo.
    func restore() async
    {
        guard active == nil else { return }
        
        if let walk = try? await WalkRequest().getActiveWalk() { begin(walk) }
    }
    
    func start(_ dog: Dog) async
    {
        guard !isBusy, let location else { return }
        isBusy = true
        defer { isBusy = false }
        
        do
        {
            try await WalkRequest().start(dogId: dog.id, at: location.coordinate)
            if let walk = try await WalkRequest().getActiveWalk() { begin(walk) }
        }
        catch { show(error) }
    }
    
    func finish() async
    {
        guard !isBusy, let active, let location else { return }
        isBusy = true
        defer { isBusy = false }
        
        do
        {
            let walk = try await WalkRequest().finish(active.id, at: location.coordinate, meters: meters)
            
            let points = route.simplified()
            if points.count > 1
            {
                try? await WalkRequest().saveRoute(points, walkId: walk.id)
            }
            
            summary = Summary(walk: walk, dog: active.dog, shelter: active.shelter, route: route)
            end()
        }
        catch { show(error) }
    }
    
    func cancel() async
    {
        guard !isBusy, let active else { return }
        isBusy = true
        defer { isBusy = false }
        
        do
        {
            try await WalkRequest().cancel(active.id)
            end()
        }
        catch { show(error) }
    }
    
    private func begin(_ walk: ActiveWalk)
    {
        let saved = UserDefaults.standard.data(forKey: Keys.walkProgress).flatMap { try? JSONDecoder().decode(Progress.self, from: $0) }
        
        if let saved, saved.walkId == walk.id
        {
            meters = saved.meters
            route = saved.route.filter { $0.count == 2 }.map { CLLocationCoordinate2D(latitude: $0[0], longitude: $0[1]) }
        }
        else
        {
            meters = 0
            route = []
        }
        
        lastPoint = nil
        summary = nil
        active = walk
        startUpdates()
    }
    
    private func end()
    {
        active = nil
        meters = 0
        route = []
        lastPoint = nil
        manager.allowsBackgroundLocationUpdates = false
        if watchers == 0 { manager.stopUpdatingLocation() }
        UserDefaults.standard.removeObject(forKey: Keys.walkProgress)
    }
    
    private func saveProgress()
    {
        guard let active else { return }
        
        let progress = Progress(walkId: active.id, meters: meters, route: route.map { [$0.latitude, $0.longitude] })
        UserDefaults.standard.set(try? JSONEncoder().encode(progress), forKey: Keys.walkProgress)
    }
    
    private func show(_ error: Error)
    {
        alert = AppAlert(title: .thatDidntWork, message: AppError(error).text)
    }
}

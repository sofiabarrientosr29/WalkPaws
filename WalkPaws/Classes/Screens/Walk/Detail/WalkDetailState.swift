import Combine
import CoreLocation
import Foundation

class WalkDetailState: ObservableObject
{
    @Published var walk = Walk()
    /// Solo lo ve el refugio: en el historial propio ya se sabe quién es.
    @Published var walker: PublicProfile?
    @Published var avatarURL: URL?
    @Published var isOngoing = false
    /// `nil` mientras carga.
    @Published var route: [CLLocationCoordinate2D]?
    @Published var hasError = false
}

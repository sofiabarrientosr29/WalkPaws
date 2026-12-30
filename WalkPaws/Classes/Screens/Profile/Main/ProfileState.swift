import Combine
import UIKit

class ProfileState: ObservableObject
{
    @Published var profile: Profile?
    @Published var avatar: UIImage?
    @Published var walks: [Walk] = []
    @Published var donations: [PointDonation] = []
    @Published var favorites: [Dog] = []
    @Published var counts: FollowTotals?
    @Published var tab = ProfileTab.walks
    /// Mientras se guarda el interruptor.
    @Published var walksPublic: Bool?
    /// Puede revisar los reportes.
    @Published var isAdmin = false
    @Published var hasLoaded = false
    @Published var hasError = false
    
    
    // MARK: - Others
    var meters: Int { walks.reduce(0) { $0 + $1.distance } }
    
    var duration: TimeInterval { walks.reduce(0) { $0 + $1.duration } }
    
    var earnedPoints: Int { walks.reduce(0) { $0 + $1.points } }
    
    var donatedPoints: Int { donations.reduce(0) { $0 + $1.points } }
    
    var availablePoints: Int { earnedPoints - donatedPoints }
}

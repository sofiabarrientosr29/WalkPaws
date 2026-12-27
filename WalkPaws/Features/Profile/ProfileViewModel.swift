import Foundation
import Observation
import UIKit

@Observable
final class ProfileViewModel
{
    private(set) var profile: Profile?
    private(set) var avatar: UIImage?
    private(set) var walks: [Walk] = []
    private(set) var donations: [PointDonation] = []
    private(set) var hasLoaded = false
    private(set) var hasError = false
    
    private var avatarPath: String?
    
    var meters: Int { walks.reduce(0) { $0 + $1.distance_m } }
    var duration: TimeInterval { walks.reduce(0) { $0 + $1.duration } }
    var earnedPoints: Int { walks.reduce(0) { $0 + $1.points } }
    var donatedPoints: Int { donations.reduce(0) { $0 + $1.points } }
    var availablePoints: Int { earnedPoints - donatedPoints }
    
    func load() async
    {
        do
        {
            async let profile = ProfileRequest.shared.getMyProfile()
            async let walks = WalkRequest.shared.getCompletedWalks()
            async let donations = PointsRequest.shared.getDonations()
            
            let result = try await (profile, walks, donations)
            
            self.profile = result.0
            self.walks = result.1
            self.donations = result.2
            hasError = false
            
            await loadAvatar()
        }
        catch
        {
            guard !Task.isCancelled else { return }
            print("ERROR LOAD PROFILE:", error)
            hasError = true
        }
        
        hasLoaded = true
    }
    
    /// Solo se descarga cuando cambia.
    private func loadAvatar() async
    {
        guard let path = profile?.avatar_path else
        {
            avatar = nil
            avatarPath = nil
            return
        }
        
        guard path != avatarPath, let data = try? await ProfileRequest.shared.getAvatar(path) else { return }
        
        avatar = UIImage(data: data)
        avatarPath = path
    }
}

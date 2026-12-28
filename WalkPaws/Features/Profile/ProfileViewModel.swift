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
    private(set) var favorites: [Dog] = []
    private(set) var counts: ProfileRequest.Counts?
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
            
            // Si esto falla, el resto del perfil se ve igual.
            async let favorites = try? DogRequest.shared.getFavorites()
            async let counts = try? ProfileRequest.shared.getCounts(result.0.id)
            if let list = await favorites { self.favorites = list }
            if let value = await counts { self.counts = value }
            
            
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
    
    func setWalksPublic(_ isPublic: Bool) async throws
    {
        try await ProfileRequest.shared.setWalksPublic(isPublic)
        profile = try await ProfileRequest.shared.getMyProfile()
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

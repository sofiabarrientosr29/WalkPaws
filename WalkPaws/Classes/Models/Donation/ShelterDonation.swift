import Foundation

/// Puntos que ha recibido un perro y quién los dio.
struct ShelterDonation: Identifiable
{
    var id = UUID()
    var dogId = UUID()
    var userId = UUID()
    var points = 0
    var createdAt = Date.now
    
    
    // MARK: - Mapping
    static func mapping(_ params: Params) -> ShelterDonation
    {
        var donation = ShelterDonation()
        
        donation.id = UUID(params["id"] as? String) ?? donation.id
        donation.dogId = UUID(params["dog_id"] as? String) ?? donation.dogId
        donation.userId = UUID(params["user_id"] as? String) ?? donation.userId
        donation.points = params["points"] as? Int ?? 0
        donation.createdAt = (params["created_at"] as? String)?.toDate() ?? donation.createdAt
        
        return donation
    }
    
    static func mappingArray(_ params: [Params]) -> [ShelterDonation]
    {
        params.map { ShelterDonation.mapping($0) }
    }
}

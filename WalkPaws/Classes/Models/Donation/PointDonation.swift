import Foundation

/// Puntos donados por la cuenta propia.
struct PointDonation: Identifiable
{
    var id = UUID()
    var points = 0
    var createdAt = Date.now
    
    /// Incluye su refugio.
    var dog: Dog?
    
    
    // MARK: - Mapping
    static func mapping(_ params: Params) -> PointDonation
    {
        var donation = PointDonation()
        
        donation.id = UUID(params["id"] as? String) ?? donation.id
        donation.points = params["points"] as? Int ?? 0
        donation.createdAt = (params["created_at"] as? String)?.toDate() ?? donation.createdAt
        donation.dog = (params["dog"] as? Params).map { Dog.mapping($0) }
        
        return donation
    }
    
    static func mappingArray(_ params: [Params]) -> [PointDonation]
    {
        params.map { PointDonation.mapping($0) }
    }
}

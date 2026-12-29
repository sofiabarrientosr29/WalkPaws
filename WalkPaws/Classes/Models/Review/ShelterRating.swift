import Foundation

/// Nota de una reseña, para calcular la media de cada refugio.
struct ShelterRating
{
    var shelterId = UUID()
    var rating = 0.0
    
    
    // MARK: - Mapping
    static func mapping(_ params: Params) -> ShelterRating
    {
        var rating = ShelterRating()
        
        rating.shelterId = UUID(params["shelter_id"] as? String) ?? rating.shelterId
        rating.rating = params["rating"] as? Double ?? 0
        
        return rating
    }
    
    static func mappingArray(_ params: [Params]) -> [ShelterRating]
    {
        params.map { ShelterRating.mapping($0) }
    }
}

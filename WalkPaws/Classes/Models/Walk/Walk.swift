import Foundation

/// Paseo terminado.
struct Walk: Identifiable
{
    var id = UUID()
    var startedAt = Date.now
    var endedAt: Date?
    var distance = 0
    var points = 0
    
    /// Solo vienen en el historial.
    var dog: Dog?
    var shelter: Shelter?
    
    
    // MARK: - Mapping
    static func mapping(_ params: Params) -> Walk
    {
        var walk = Walk()
        
        walk.id = UUID(params["id"] as? String) ?? walk.id
        walk.startedAt = (params["started_at"] as? String)?.toDate() ?? walk.startedAt
        walk.endedAt = (params["ended_at"] as? String)?.toDate()
        walk.distance = params["distance_m"] as? Int ?? 0
        walk.points = params["points"] as? Int ?? 0
        walk.dog = (params["dog"] as? Params).map { Dog.mapping($0) }
        walk.shelter = (params["shelter"] as? Params).map { Shelter.mapping($0) }
        
        return walk
    }
    
    static func mappingArray(_ params: [Params]) -> [Walk]
    {
        params.map { Walk.mapping($0) }
    }
    
    
    // MARK: - Others
    var duration: TimeInterval { max(0, (endedAt ?? startedAt).timeIntervalSince(startedAt)) }
    
    static func points(meters: Double) -> Int
    {
        min(Constants.maxWalkPoints, Int(meters / 100))
    }
}

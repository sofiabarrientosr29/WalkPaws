import Foundation

/// Paseo visto por el refugio, con quién lo hizo.
struct ShelterWalk: Identifiable
{
    var id = UUID()
    var userId = UUID()
    var dogId = UUID()
    var status = WalkStatus.active
    var startedAt = Date.now
    var endedAt: Date?
    var distance = 0
    
    
    // MARK: - Mapping
    static func mapping(_ params: Params) -> ShelterWalk
    {
        var walk = ShelterWalk()
        
        walk.id = UUID(params["id"] as? String) ?? walk.id
        walk.userId = UUID(params["user_id"] as? String) ?? walk.userId
        walk.dogId = UUID(params["dog_id"] as? String) ?? walk.dogId
        walk.status = WalkStatus.from(params["status"] as? String)
        walk.startedAt = (params["started_at"] as? String)?.toDate() ?? walk.startedAt
        walk.endedAt = (params["ended_at"] as? String)?.toDate()
        walk.distance = params["distance_m"] as? Int ?? 0
        
        return walk
    }
    
    static func mappingArray(_ params: [Params]) -> [ShelterWalk]
    {
        params.map { ShelterWalk.mapping($0) }
    }
    
    
    // MARK: - Others
    /// Un paseo sin terminar deja de contar a las 6 horas, igual que en Supabase.
    var isOngoing: Bool { status == .active && Date.now.timeIntervalSince(startedAt) < Constants.walkExpiration }
    var duration: TimeInterval { max(0, (endedAt ?? .now).timeIntervalSince(startedAt)) }
}

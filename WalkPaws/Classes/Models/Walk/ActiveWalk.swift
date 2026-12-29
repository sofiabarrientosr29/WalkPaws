import Foundation

/// Paseo en curso, con el perro y el refugio al que hay que volver.
struct ActiveWalk: Identifiable
{
    var id = UUID()
    var startedAt = Date.now
    var dog = Dog()
    var shelter = Shelter()
    
    
    // MARK: - Mapping
    static func mapping(_ params: Params) -> ActiveWalk
    {
        var walk = ActiveWalk()
        
        walk.id = UUID(params["id"] as? String) ?? walk.id
        walk.startedAt = (params["started_at"] as? String)?.toDate() ?? walk.startedAt
        walk.dog = Dog.mapping(params["dog"] as? Params ?? [:])
        walk.shelter = Shelter.mapping(params["shelter"] as? Params ?? [:])
        
        return walk
    }
    
    static func mappingArray(_ params: [Params]) -> [ActiveWalk]
    {
        params.map { ActiveWalk.mapping($0) }
    }
}

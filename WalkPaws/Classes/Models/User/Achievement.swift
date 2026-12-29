import Foundation

/// Logros que se consiguen paseando, donando y conociendo perros.
struct Achievement: Identifiable
{
    let title: LocalizedStringResource
    let detail: LocalizedStringResource
    let icon: String
    let value: Int
    let goal: Int
    
    var id: String { icon }
    var isDone: Bool { value >= goal }
    
    static func all(walks: [Walk], donated: Int) -> [Achievement]
    {
        let km = walks.reduce(0) { $0 + $1.distance } / 1000
        let dogs = Set(walks.compactMap { $0.dog?.id }).count
        let shelters = Set(walks.compactMap { $0.shelter?.id }).count
        
        return [
            Achievement(title: .firstSteps, detail: .finishYourFirstWalk, icon: "pawprint.fill", value: walks.count, goal: 1),
            Achievement(title: .goodPace, detail: .finish5Walks, icon: "figure.walk", value: walks.count, goal: 5),
            Achievement(title: .unstoppable, detail: .finish25Walks, icon: "flame.fill", value: walks.count, goal: 25),
            Achievement(title: .tenKilometres, detail: .walk10Km, icon: "map.fill", value: km, goal: 10),
            Achievement(title: .marathon, detail: .walk42Km, icon: "medal.fill", value: km, goal: 42),
            Achievement(title: .everyonesFriend, detail: .walk5DifferentDogs, icon: "dog.fill", value: dogs, goal: 5),
            Achievement(title: .explorer, detail: .walkAt3Shelters, icon: "safari.fill", value: shelters, goal: 3),
            Achievement(title: .hugeHeart, detail: .donate50Points, icon: "heart.fill", value: donated, goal: 50)
        ]
    }
}

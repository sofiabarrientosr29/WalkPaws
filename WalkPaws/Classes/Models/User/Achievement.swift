import SwiftUI

/// Logros que se consiguen paseando, donando y conociendo perros.
struct Achievement: Identifiable
{
    let title: LocalizedStringResource
    let detail: LocalizedStringResource
    let icon: ImageResource
    let value: Int
    let goal: Int
    
    var id: String { title.key }
    var isDone: Bool { value >= goal }
    
    static func all(walks: [Walk], donated: Int) -> [Achievement]
    {
        let km = walks.reduce(0) { $0 + $1.distance } / 1000
        let dogs = Set(walks.compactMap { $0.dog?.id }).count
        let shelters = Set(walks.compactMap { $0.shelter?.id }).count
        
        return [
            Achievement(title: .firstSteps, detail: .finishYourFirstWalk, icon: .icnPawFill, value: walks.count, goal: 1),
            Achievement(title: .goodPace, detail: .finish5Walks, icon: .icnWalk, value: walks.count, goal: 5),
            Achievement(title: .unstoppable, detail: .finish25Walks, icon: .icnFlame, value: walks.count, goal: 25),
            Achievement(title: .tenKilometres, detail: .walk10Km, icon: .icnMap, value: km, goal: 10),
            Achievement(title: .marathon, detail: .walk42Km, icon: .icnMedal, value: km, goal: 42),
            Achievement(title: .everyonesFriend, detail: .walk5DifferentDogs, icon: .icnDogFace, value: dogs, goal: 5),
            Achievement(title: .explorer, detail: .walkAt3Shelters, icon: .icnCompass, value: shelters, goal: 3),
            Achievement(title: .hugeHeart, detail: .donate50Points, icon: .icnHeartFill, value: donated, goal: 50)
        ]
    }
}

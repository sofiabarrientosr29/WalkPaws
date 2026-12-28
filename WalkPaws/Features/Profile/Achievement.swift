import Foundation

/// Logros que se consiguen paseando, donando y conociendo perros.
struct Achievement: Identifiable
{
    let title: String
    let detail: String
    let icon: String
    let value: Int
    let goal: Int
    
    var id: String { title }
    var isDone: Bool { value >= goal }
    
    static func all(walks: [Walk], donated: Int) -> [Achievement]
    {
        let km = walks.reduce(0) { $0 + $1.distance_m } / 1000
        let dogs = Set(walks.compactMap { $0.dog?.id }).count
        let shelters = Set(walks.compactMap { $0.shelter?.id }).count
        
        return [
            Achievement(title: tr("Primeros pasos"), detail: tr("Termina tu primer paseo"), icon: "pawprint.fill", value: walks.count, goal: 1),
            Achievement(title: tr("Buen ritmo"), detail: tr("Termina 5 paseos"), icon: "figure.walk", value: walks.count, goal: 5),
            Achievement(title: tr("Imparable"), detail: tr("Termina 25 paseos"), icon: "flame.fill", value: walks.count, goal: 25),
            Achievement(title: tr("Diez kilómetros"), detail: tr("Camina 10 km en total"), icon: "map.fill", value: km, goal: 10),
            Achievement(title: tr("Maratón"), detail: tr("Camina 42 km en total"), icon: "medal.fill", value: km, goal: 42),
            Achievement(title: tr("Amigo de todos"), detail: tr("Pasea a 5 perros distintos"), icon: "dog.fill", value: dogs, goal: 5),
            Achievement(title: tr("Explorador"), detail: tr("Pasea en 3 refugios"), icon: "safari.fill", value: shelters, goal: 3),
            Achievement(title: tr("Corazón enorme"), detail: tr("Dona 50 puntos"), icon: "heart.fill", value: donated, goal: 50)
        ]
    }
}

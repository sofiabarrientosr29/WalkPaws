import Combine
import Foundation

@MainActor
class ShelterWalksState: ObservableObject
{
    /// Lo escrito en el buscador. Al elegir un perro queda su nombre.
    @Published var query = ""
    @Published var dogId: UUID?
    
    let store = ShelterManager.shared
    let visits = VisitManager.shared
    
    
    // MARK: - Others
    /// Perros cuyo nombre contiene lo escrito, mientras no se haya elegido uno.
    var suggestions: [Dog]
    {
        guard dogId == nil, !query.trimmed.isEmpty else { return [] }
        return store.dogs.filter { $0.name.localizedStandardContains(query.trimmed) }
    }
    
    var walks: [ShelterWalk] { store.walks.filter { dogId == nil || $0.dogId == dogId } }
}

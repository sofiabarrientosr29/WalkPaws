import Observation
import SwiftUI

/// Abre pantallas enteras encima de la actual.
@MainActor
@Observable
final class NavigationManager
{
    struct Screen: Hashable
    {
        let id = UUID()
        let view: AnyView
        
        static func == (lhs: Screen, rhs: Screen) -> Bool { lhs.id == rhs.id }
        func hash(into hasher: inout Hasher) { hasher.combine(id) }
    }
    
    private(set) static var shared = NavigationManager()
    
    var path: [Screen] = []
    
    
    // MARK: - Methods
    /// `remove` son las pantallas que se quitan de debajo: con `.max` solo queda la nueva.
    func push(_ screen: some View, remove: Int = 0)
    {
        path = path.dropLast(min(remove, path.count)) + [Screen(view: screen.any)]
    }
    
    func popToRoot()
    {
        path = []
    }
    
    static func reset() { shared = NavigationManager() }
}

import Observation
import SwiftUI

/// Abre pantallas enteras encima de las secciones de la app.
@Observable
final class Router
{
    struct Screen: Hashable
    {
        let id = UUID()
        let content: () -> AnyView
        
        static func == (a: Screen, b: Screen) -> Bool { a.id == b.id }
        func hash(into hasher: inout Hasher) { hasher.combine(id) }
    }
    
    var path: [Screen] = []
    
    func open<Content: View>(@ViewBuilder _ content: @escaping () -> Content)
    {
        path.append(Screen { AnyView(content()) })
    }
    
    func closeAll()
    {
        path = []
    }
}

// MARK: - Fichas
extension Router
{
    func open(_ dog: Dog, _ shelter: Shelter) { open { DogDetailView(dog: dog, shelter: shelter) } }
    func open(_ shelter: Shelter) { open { ShelterDetailView(shelter: shelter) } }
    func open(_ profile: PublicProfile) { open { UserProfileView(profile: profile) } }
    
    func open(_ post: Post)
    {
        let viewModel = SocialViewModel()
        Task { await viewModel.prepare(post) }
        open { PostDetailView(post: post, viewModel: viewModel) }
    }
    
    func open(_ author: Author)
    {
        switch author
        {
        case .user(let profile): open(profile)
        case .shelter(let shelter): open(shelter)
        }
    }
}

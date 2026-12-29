import SwiftUI

/// Sección de la barra de abajo. Cada tipo de cuenta tiene las suyas.
struct ContainerSection: Identifiable, Equatable
{
    var id: String
    var image: Image
    var selected: Image
    var title: LocalizedStringResource
    var view: @MainActor (ContainerViewModel, Binding<Bool>) -> AnyView
    
    
    // MARK: - Cases
    static let walker: [ContainerSection] = [home, search, walk, social, profile]
    static let shelter: [ContainerSection] = [shelterHome, shelterDogs, shelterWalks, social, shelterProfile]
    
    static let home = ContainerSection(id: "home", image: Image("icn_home_off"), selected: Image("icn_home"), title: .home)
    {
        container, isScrolled in
        HomeScreen(viewModel: container.home, isScrolled: isScrolled, onSearch: container.openSearch, onWalk: { container.select(walk) }).any
    }
    
    static let search = ContainerSection(id: "search", image: Image("icn_search_off"), selected: Image("icn_search"), title: .search)
    {
        container, isScrolled in
        SearchScreen(viewModel: container.search, isScrolled: isScrolled).any
    }
    
    static let walk = ContainerSection(id: "walk", image: Image("icn_dog_off"), selected: Image("icn_dog"), title: .goWalking)
    {
        _, isScrolled in
        WalkScreen(isScrolled: isScrolled).any
    }
    
    static let social = ContainerSection(id: "social", image: Image("icn_image_off"), selected: Image("icn_image"), title: .social)
    {
        container, isScrolled in
        SocialScreen(viewModel: container.social, isScrolled: isScrolled).any
    }
    
    static let profile = ContainerSection(id: "profile", image: Image("icn_profile_off"), selected: Image("icn_profile"), title: .profile)
    {
        container, isScrolled in
        ProfileScreen(viewModel: container.profile, isScrolled: isScrolled, onWalk: { container.select(walk) }).any
    }
    
    static let shelterHome = ContainerSection(id: "shelterHome", image: Image("icn_home_off"), selected: Image("icn_home"), title: .home)
    {
        container, isScrolled in
        ShelterHomeScreen(isScrolled: isScrolled, onDogs: { container.select(shelterDogs) }, onWalks: { container.select(shelterWalks) }).any
    }
    
    static let shelterDogs = ContainerSection(id: "shelterDogs", image: Image("icn_dog_off"), selected: Image("icn_dog"), title: .dogs)
    {
        _, isScrolled in
        ManagedDogsScreen(isScrolled: isScrolled).any
    }
    
    static let shelterWalks = ContainerSection(id: "shelterWalks", image: Image(systemName: "pawprint"), selected: Image(systemName: "pawprint.fill"), title: .walks)
    {
        _, isScrolled in
        ShelterWalksScreen(isScrolled: isScrolled).any
    }
    
    static let shelterProfile = ContainerSection(id: "shelterProfile", image: Image("icn_profile_off"), selected: Image("icn_profile"), title: .shelter)
    {
        _, isScrolled in
        MyShelterScreen(isScrolled: isScrolled).any
    }
    
    
    // MARK: - Equatable
    static func == (lhs: ContainerSection, rhs: ContainerSection) -> Bool
    {
        lhs.id == rhs.id
    }
}

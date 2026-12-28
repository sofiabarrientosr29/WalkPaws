import SwiftUI

enum ShelterTab: TabItem
{
    case home, dogs, walks, social, profile
    
    var title: String
    {
        switch self
        {
        case .home: tr("Inicio")
        case .dogs: tr("Perros")
        case .walks: tr("Paseos")
        case .social: tr("Social")
        case .profile: tr("Refugio")
        }
    }
    
    func icon(isSelected: Bool) -> Image
    {
        let suffix = isSelected ? "" : "_off"
        
        return switch self
        {
        case .home: Image("icn_home" + suffix)
        case .dogs: Image("icn_dog" + suffix)
        case .walks: Image(systemName: isSelected ? "pawprint.fill" : "pawprint")
        case .social: Image("icn_image" + suffix)
        case .profile: Image("icn_profile" + suffix)
        }
    }
}

/// Contenedor de la app para un refugio: panel, perros, paseos, Social y ficha.
struct ShelterMainView: View
{
    @Environment(\.scenePhase) private var scenePhase
    @State private var tab = ShelterTab.home
    @State private var isScrolled = false
    @State private var store: ShelterStore
    @State private var social = SocialViewModel()
    @State private var router = Router()
    @State private var visits: VisitStore
    @State private var notices: NoticeStore
    /// Un refugio no pasea, pero las fichas de los perros lo necesitan.
    @State private var walk = WalkSession()
    
    init()
    {
        let store = ShelterStore(), visits = VisitStore(isShelter: true)
        _store = State(initialValue: store)
        _visits = State(initialValue: visits)
        _notices = State(initialValue: NoticeStore(visits: visits, shelter: store))
    }
    
    var body: some View
    {
        NavigationStack(path: $router.path)
        {
            VStack(spacing: 0)
            {
                MainHeader(showsLine: isScrolled)
                content.frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) { MainTabBar(selection: $tab) }
            .background(Colors.beis)
            .ignoresSafeArea(.keyboard)
            .onChange(of: tab)
            {
                isScrolled = false
                refresh()
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Router.Screen.self) { $0.content() }
        }
        .environment(store)
        .environment(walk)
        .environment(router)
        .environment(visits)
        .environment(notices)
        .task { await store.load() }
        .task { await visits.load() }
        .task { await notices.load() }
        .onChange(of: scenePhase) { if scenePhase == .active { refresh() } }
    }
    
    /// Pone al día lo que haya cambiado fuera: paseos, donaciones o visitas nuevas.
    private func refresh()
    {
        guard store.hasLoaded else { return }
        Task { await store.load() }
        Task { await visits.load() }
        Task { await notices.load() }
    }
    
    @ViewBuilder
    private var content: some View
    {
        if tab == .social { SocialView(viewModel: social, isScrolled: $isScrolled) }
        else
        {
            ScrollView
            {
                Group
                {
                    if store.hasLoaded { section }
                    else if store.hasError
                    {
                        VStack(spacing: 18)
                        {
                            DoodleMessage(image: .dogSearch, title: tr("No se pudo cargar"), message: tr("Revisa tu conexión e inténtalo de nuevo."))
                            PrimaryButton(title: tr("Reintentar")) { Task { await store.load() } }
                            LogoutButton()
                        }
                        .padding(.top, 30)
                    }
                    else { ProgressView().tint(Colors.darkGreen).padding(.top, 90) }
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .id(tab)
            .refreshable
            {
                async let calendar: Void = visits.load()
                await store.load()
                await calendar
            }
            .onScrollGeometryChange(for: Bool.self, of: { $0.contentOffset.y > 0 }) { isScrolled = $1 }
        }
    }
    
    @ViewBuilder
    private var section: some View
    {
        switch tab
        {
        case .home: ShelterHomeView(onDogs: { tab = .dogs }, onWalks: { tab = .walks })
        case .dogs: ManagedDogsView()
        case .walks: ShelterWalksView()
        case .profile: MyShelterView()
        case .social: EmptyView()
        }
    }
}

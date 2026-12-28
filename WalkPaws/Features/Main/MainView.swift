import SwiftUI

/// Contenedor de la app con sesión iniciada: cabecera, sección actual y barra inferior.
struct MainView: View
{
    @State private var tab: MainTab = .home
    @State private var isScrolled = false
    @State private var home: HomeViewModel
    @State private var search: SearchViewModel
    @State private var walk = WalkSession()
    @State private var profile = ProfileViewModel()
    @State private var social = SocialViewModel()
    @State private var router = Router()
    @State private var visits: VisitStore
    @State private var notices: NoticeStore
    
    @Environment(\.scenePhase) private var scenePhase
    
    init(home: HomeViewModel = HomeViewModel(), search: SearchViewModel = SearchViewModel())
    {
        let visits = VisitStore()
        _visits = State(initialValue: visits)
        _notices = State(initialValue: NoticeStore(visits: visits))
        _home = State(initialValue: home)
        _search = State(initialValue: search)
    }
    
    var body: some View
    {
        NavigationStack(path: $router.path)
        {
            sections
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(for: Router.Screen.self) { $0.content() }
        }
        .appAlert($walk.alert)
        .onChange(of: walk.active?.id)
        {
            if walk.active != nil
            {
                router.closeAll()
                tab = .walk
            }
        }
        .environment(walk)
        .environment(router)
        .environment(visits)
        .environment(notices)
        .task { await walk.restore() }
        .task { await notices.load() }
        .onChange(of: scenePhase)
        {
            guard scenePhase == .active, notices.hasLoaded else { return }
            Task { await visits.load() }
            Task { await notices.load() }
        }
    }
    
    private var sections: some View
    {
        VStack(spacing: 0)
        {
            // Durante el paseo el mapa ocupa toda la pantalla.
            if tab != .walk || walk.active == nil { MainHeader(showsLine: isScrolled) }
            
            content.frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { MainTabBar(selection: $tab) }
        .background(Colors.beis)
        .ignoresSafeArea(.keyboard) // El teclado tapa la barra inferior en vez de empujarla.
        .onChange(of: tab) { isScrolled = false }
    }
    
    @ViewBuilder
    private var content: some View
    {
        switch tab
        {
        case .home:
            HomeView(
                viewModel: home,
                isScrolled: $isScrolled,
                onSearch: { openSearch($0, filter: $1) },
                onWalk: { tab = .walk }
            )
            
        case .search: SearchView(viewModel: search, isScrolled: $isScrolled)
        case .walk: WalkView(isScrolled: $isScrolled)
        case .social: SocialView(viewModel: social, isScrolled: $isScrolled)
        case .profile: ProfileView(viewModel: profile, isScrolled: $isScrolled) { tab = .walk }
        }
    }
    
    private func openSearch(_ type: SearchType, filter: ShelterFilter?)
    {
        search.open(type, filter: filter)
        tab = .search
    }
}

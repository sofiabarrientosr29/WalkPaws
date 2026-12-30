import Combine

class ContainerViewModel: BaseViewModel
{
    @Published var selected: ContainerSection
    /// Con la pantalla bajada, la cabecera enseña su línea.
    @Published var isScrolled = false
    
    let sections: [ContainerSection]
    let isShelter: Bool
    
    // Viven aquí para no volver a cargar todo al cambiar de sección.
    let home = HomeViewModel()
    let search = SearchViewModel()
    let social = SocialViewModel()
    let profile = ProfileViewModel()
    
    
    // MARK: - Init
    init()
    {
        let type = AppSingleton.shared.userType ?? .walker
        
        sections = type.sections
        isShelter = type == .shelter
        selected = type == .shelter ? .shelterHome : .home
        
        super.init()
    }
    
    
    // MARK: - Methods
    func onFirstAppear()
    {
        Task { await NoticeManager.shared.load() }
        Task { await MessageManager.shared.load() }
        Task { await MessageManager.shared.loadBlocked() }
        
        if isShelter
        {
            Task { await ShelterManager.shared.load() }
            Task { await VisitManager.shared.load() }
        }
        else { Task { await WalkManager.shared.restore() } }
    }
    
    /// Pone al día lo que haya cambiado fuera: paseos, donaciones o visitas nuevas.
    func refresh()
    {
        guard isShelter ? ShelterManager.shared.hasLoaded : NoticeManager.shared.hasLoaded else { return }
        
        if isShelter { Task { await ShelterManager.shared.load() } }
        Task { await VisitManager.shared.load() }
        Task { await NoticeManager.shared.load() }
        Task { await MessageManager.shared.load() }
    }
    
    func select(_ section: ContainerSection)
    {
        guard section != selected else { return }
        
        selected = section
        if isShelter { refresh() }
    }
    
    func openSearch(_ type: SearchType, filter: ShelterFilter?)
    {
        search.open(type, filter: filter)
        select(.search)
    }
    
    /// Al empezar un paseo se cierra todo y se ve el mapa.
    func showWalk()
    {
        NavigationManager.shared.popToRoot()
        select(.walk)
    }
    
    func openCalendar()
    {
        if isShelter { push(ShelterAgendaScreen()) }
        else { push(CalendarScreen()) }
    }
    
    func openNotices()
    {
        push(NoticesScreen())
    }
}

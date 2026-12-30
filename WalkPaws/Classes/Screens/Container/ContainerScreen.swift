import SwiftUI

/// Contenedor de la app con sesión iniciada: cabecera, sección actual y barra inferior.
struct ContainerScreen: View
{
    @StateObject var viewModel = ContainerViewModel()
    
    @Environment(\.scenePhase) private var scenePhase
    
    
    // MARK: - Body
    var body: some View
    {
        NavigationContainer
        {
            BaseScreen(viewModel.uiState)
            {
                VStack(spacing: 0)
                {
                    // Durante el paseo el mapa ocupa toda la pantalla.
                    if viewModel.selected != .walk || WalkManager.shared.active == nil
                    {
                        ContainerHeader(isShelter: viewModel.isShelter, showsLine: viewModel.isScrolled, onCalendar: viewModel.openCalendar, onMessages: viewModel.openMessages, onNotices: viewModel.openNotices)
                    }
                    
                    viewModel.selected.view(viewModel, $viewModel.isScrolled)
                        .id(viewModel.selected.id)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .safeAreaInset(edge: .bottom, spacing: 0)
                {
                    ContainerSectionView(sections: viewModel.sections, selected: viewModel.selected, onSelect: viewModel.select)
                }
                .background(Colors.beis)
                .ignoresSafeArea(.keyboard) // El teclado tapa la barra inferior en vez de empujarla.
            }
        }
        .appAlert(Bindable(WalkManager.shared).alert)
        .onFirstAppear { viewModel.onFirstAppear() }
        .onChange(of: viewModel.selected) { viewModel.isScrolled = false }
        .onChange(of: WalkManager.shared.active?.id) { if WalkManager.shared.active != nil { viewModel.showWalk() } }
        .onChange(of: scenePhase) { if scenePhase == .active { viewModel.refresh() } }
    }
}

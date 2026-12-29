import MapKit
import SwiftUI

/// Buscador de refugios con filtros y mapa. Lo comparten Pasear y las visitas.
struct ShelterFinderScreen: View
{
    @StateObject var viewModel = ShelterFinderViewModel()
    @Binding var isScrolled: Bool
    let onSelect: (Shelter) -> Void
    let header: AnyView
    
    
    // MARK: - Init
    init(isScrolled: Binding<Bool>, onSelect: @escaping (Shelter) -> Void, @ViewBuilder header: () -> some View)
    {
        _isScrolled = isScrolled
        self.onSelect = onSelect
        self.header = header().any
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            ShelterFinderView(
                state: viewModel.state,
                isScrolled: $isScrolled,
                header: header,
                onSelect: onSelect,
                onRefresh: viewModel.load
            )
        }
        .task { await viewModel.load() }
    }
}


struct ShelterFinderView: View
{
    @ObservedObject var state: ShelterFinderState
    @Binding var isScrolled: Bool
    var header: AnyView = EmptyView().any
    var onSelect: (Shelter) -> Void = { _ in }
    var onRefresh: () async -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            let matches = state.matches
            
            VStack(alignment: .leading, spacing: 16)
            {
                header
                
                if state.manager.isDenied { LocationNotice(message: .locationForNearby) }
                
                SearchField(placeholder: .nameCityOrStreet, text: $state.text)
                
                ShelterFilterBar(filters: $state.filters, cities: state.cities, options: state.options)
                    .padding(.horizontal, -20)
                
                // Al escribir, el teclado taparía los resultados si el mapa siguiera encima.
                if state.text.trimmed.isEmpty, state.shelters.isEmpty || !matches.isEmpty { ShelterFinderMap(state: state, shelters: matches, onSelect: onSelect) }
                
                ShelterFinderResults(state: state, matches: matches, onSelect: onSelect)
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.immediately)
        .refreshable { await onRefresh() }
        .onChange(of: state.text) { state.limit = state.pageSize }
        .onChange(of: state.filters)
        {
            state.limit = state.pageSize
            withAnimation { state.camera = .automatic }
        }
        .onScrollGeometryChange(for: Bool.self, of: { $0.contentOffset.y > 0 }) { isScrolled = $1 }
        .onAppear { state.manager.watch() }
        .onDisappear { state.manager.unwatch() }
    }
}


// MARK: - Preview
#Preview { ShelterFinderView(state: ShelterFinderState(), isScrolled: .constant(false)) }

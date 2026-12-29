import SwiftUI

struct SearchScreen: View
{
    @StateObject var viewModel: SearchViewModel
    @Binding var isScrolled: Bool
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            SearchView(
                state: viewModel.state,
                isScrolled: $isScrolled,
                onSearch: viewModel.search,
                onShelter: viewModel.openShelter,
                onDog: viewModel.openDog,
                onProfile: viewModel.openProfile,
                onFollowShelter: viewModel.follow,
                onFollowProfile: viewModel.follow
            )
        }
        .task { await viewModel.loadFollowing() }
    }
}


struct SearchView: View
{
    @ObservedObject var state: SearchState
    @Binding var isScrolled: Bool
    var onSearch: () async -> Void = {}
    var onShelter: (Shelter) -> Void = { _ in }
    var onDog: (Dog) -> Void = { _ in }
    var onProfile: (PublicProfile) -> Void = { _ in }
    var onFollowShelter: (Shelter) -> Void = { _ in }
    var onFollowProfile: (PublicProfile) -> Void = { _ in }
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 16)
            {
                SearchField(placeholder: state.placeholder, text: $state.query.text)
                    .padding(.horizontal, 20)
                
                SearchTypePicker(selection: $state.query.type)
                    .padding(.horizontal, 20)
                
                if state.query.type == .shelters
                {
                    ShelterFilterBar(filters: $state.filters, cities: state.cities) { if $0 == .nearby { state.location.request() } }
                    
                    if state.filters.options.contains(.nearby), state.location.isDenied
                    {
                        LocationNotice(message: .locationToSort).padding(.horizontal, 20)
                    }
                }
                
                if state.query.type == .dogs { DogFilterBar(filters: $state.dogFilters, cities: state.dogCities) }
                
                SearchResults(state: state, onSearch: onSearch, onShelter: onShelter, onDog: onDog, onProfile: onProfile, onFollowShelter: onFollowShelter, onFollowProfile: onFollowProfile).padding(.horizontal, 20)
            }
            .padding(.top, 6)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.immediately)
        .refreshable { await onSearch() }
        .onScrollGeometryChange(for: Bool.self, of: { $0.contentOffset.y > 0 }) { isScrolled = $1 }
        .task(id: state.query) { await onSearch() }
    }
}


// MARK: - Preview
#Preview { SearchView(state: SearchState(), isScrolled: .constant(false)) }

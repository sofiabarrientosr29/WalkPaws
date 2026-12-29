import SwiftUI

struct HomeScreen: View
{
    @StateObject var viewModel: HomeViewModel
    @Binding var isScrolled: Bool
    let onSearch: (SearchType, ShelterFilter?) -> Void
    let onWalk: () -> Void
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            HomeView(
                state: viewModel.state,
                isScrolled: $isScrolled,
                onSearch: onSearch,
                onWalk: onWalk,
                onRefresh: viewModel.load,
                onDog: viewModel.openDog,
                onDay: viewModel.openCalendar,
                onVisit: viewModel.openVisit
            )
        }
        .task { await viewModel.load() }
    }
}


struct HomeView: View
{
    @ObservedObject var state: HomeState
    @Binding var isScrolled: Bool
    var onSearch: (SearchType, ShelterFilter?) -> Void = { _, _ in }
    var onWalk: () -> Void = {}
    var onRefresh: () async -> Void = {}
    var onDog: (Dog) -> Void = { _ in }
    var onDay: (Date) -> Void = { _ in }
    var onVisit: (Visit) -> Void = { _ in }
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            VStack(spacing: 24)
            {
                hero
                
                Group
                {
                    QuickActions(onSearch: onSearch)
                    HomeWalkCard(state: state, onWalk: onWalk)
                    HomeStats(state: state)
                }
                .padding(.horizontal, 20)
                
                if !state.operationDogs.isEmpty { HomeOperations(state: state, onDog: onDog) }
                HomeFeatured(state: state, onSearch: onSearch, onDog: onDog)
            }
            .padding(.bottom, 28)
        }
        .refreshable { await onRefresh() }
        .onScrollGeometryChange(for: Bool.self, of: { $0.contentOffset.y > 0 }) { isScrolled = $1 }
    }
    
    // MARK: - Sections
    private var hero: some View
    {
        VStack(alignment: .leading, spacing: 2)
        {
            Text(state.firstName.map { .helloName($0) } ?? .hello)
                .font(Fonts.hand(34))
                .foregroundStyle(Colors.darkGreen)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.horizontal, 20)
                .accessibilityAddTraits(.isHeader)
            
            Text(.homeSubtitle)
                .style(Styles.text1)
                .padding(.horizontal, 20)
            
            HomeCalendar(onDay: onDay, onVisit: onVisit)
                .padding(.horizontal, 20)
                .padding(.top, 14)
        }
        .padding(.top, 8)
    }
}


// MARK: - Preview
#Preview { HomeView(state: HomeState(), isScrolled: .constant(false)) }

import SwiftUI

struct ShelterDetailScreen: View
{
    @StateObject var viewModel: ShelterDetailViewModel
    
    
    // MARK: - Init
    init(shelter: Shelter)
    {
        _viewModel = StateObject(wrappedValue: ShelterDetailViewModel(shelter: shelter))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            ShelterDetailView(
                state: viewModel.state,
                onReviews: viewModel.updateRating,
                onFollow: viewModel.toggleFollow,
                onMessage: viewModel.message,
                onUnblock: viewModel.unblock,
                onFollowers: viewModel.openFollowers,
                onOptions: viewModel.showOptions,
                onVisit: viewModel.proposeVisit,
                onDog: viewModel.open
            )
        }
        .task { await viewModel.loadDogs() }
        .task { await viewModel.loadFollowers() }
    }
}


struct ShelterDetailView: View
{
    @ObservedObject var state: ShelterDetailState
    var onReviews: ([Review]) -> Void = { _ in }
    var onFollow: () -> Void = {}
    var onMessage: () -> Void = {}
    var onUnblock: () -> Void = {}
    var onFollowers: () -> Void = {}
    var onOptions: () -> Void = {}
    var onVisit: () -> Void = {}
    var onDog: (Dog) -> Void = { _ in }
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            ShelterHeader(state: state, onFollow: onFollow, onMessage: onMessage, onUnblock: onUnblock, onFollowers: onFollowers)
            
            VStack(alignment: .leading, spacing: 20)
            {
                ShelterActions(state: state)
                if !state.session.isShelter, !state.isBlocked { PrimaryButton(title: .requestAVisit) { onVisit() } }
                
                DetailSection(title: .theirDogs) { dogsGrid }
                
                if let description = state.shelter.description, !description.isEmpty
                {
                    DetailSection(title: .aboutTheShelter)
                    {
                        Text(description)
                            .style(Styles.text2)
                    }
                }
                
                ReviewsScreen(subject: .shelter(state.shelter.id), name: state.shelter.name, onLoad: onReviews)
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 28)
        }
        .detailScreen(isFloating: true)
        {
            if !state.isMine
            {
                Button(action: onOptions) { CircleIcon(icon: .icnMore) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(.moreOptions)
            }
        }
    }
    
    // MARK: - Sections
    @ViewBuilder
    private var dogsGrid: some View
    {
        if state.isLoadingDogs
        {
            ProgressView().tint(Colors.darkGreen).frame(maxWidth: .infinity)
        }
        else if state.dogs.isEmpty
        {
            Text(state.hasDogsError ? .dogsNotLoaded : .noDogsAddedYet)
                .style(Styles.detail1)
        }
        else
        {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible())], spacing: 14)
            {
                ForEach(state.dogs)
                {
                    dog in
                    Button { onDog(dog) } label: { DogCard(dog: dog) }
                        .buttonStyle(.plain)
                }
            }
        }
    }
}


// MARK: - Preview
#Preview { ShelterDetailView(state: ShelterDetailState()) }

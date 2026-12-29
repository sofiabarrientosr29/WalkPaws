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
                onVisit: viewModel.proposeVisit,
                onDog: viewModel.open
            )
        }
        .task { await viewModel.loadDogs() }
    }
}


struct ShelterDetailView: View
{
    @ObservedObject var state: ShelterDetailState
    var onReviews: ([Review]) -> Void = { _ in }
    var onFollow: () -> Void = {}
    var onVisit: () -> Void = {}
    var onDog: (Dog) -> Void = { _ in }
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 20)
            {
                ShelterPhoto(url: state.shelter.bannerImageUrl ?? state.shelter.profileImageUrl)
                    .frame(height: 210)
                    .clipShape(SketchShape(radius: 22, seed: 14))
                    .overlay { SketchShape(radius: 22, seed: 14).stroke(Colors.darkGreen, lineWidth: 2) }
                
                ShelterHeader(state: state, onFollow: onFollow)
                ShelterActions(state: state)
                if !state.session.isShelter { PrimaryButton(title: .requestAVisit) { onVisit() } }
                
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
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .detailScreen()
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

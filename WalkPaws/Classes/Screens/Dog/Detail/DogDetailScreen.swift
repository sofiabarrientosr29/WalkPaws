import SwiftUI

struct DogDetailScreen: View
{
    @StateObject var viewModel: DogDetailViewModel
    
    
    // MARK: - Init
    init(dog: Dog, shelter: Shelter)
    {
        _viewModel = StateObject(wrappedValue: DogDetailViewModel(dog: dog, shelter: shelter))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            DogDetailView(
                state: viewModel.state,
                onReviews: viewModel.updateRating,
                onFavorite: viewModel.toggleFavorite,
                onDonate: viewModel.donate,
                onWalk: viewModel.startWalk,
                onDirections: viewModel.openDirections
            )
        }
        .task { await viewModel.load() }
    }
}


struct DogDetailView: View
{
    @ObservedObject var state: DogDetailState
    var onReviews: ([Review]) -> Void = { _ in }
    var onFavorite: () -> Void = {}
    var onDonate: () -> Void = {}
    var onWalk: () -> Void = {}
    var onDirections: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 20)
            {
                DogGallery(state: state)
                DogHeader(state: state)
                DogFacts(state: state)
                DogPoints(state: state, onDonate: onDonate)
                
                if !state.dog.personality.isEmpty
                {
                    DetailSection(title: .personality)
                    {
                        FlowLayout
                        {
                            ForEach(state.dog.personality, id: \.self)
                            {
                                Text($0)
                                    .style(Styles.message)
                                    .padding(.horizontal, 14)
                                    .frame(height: 34)
                                    .sketchCard(fill: Colors.softOrange, lineWidth: 1.4, radius: 17, seed: UInt64($0.count), offset: 2)
                            }
                        }
                    }
                }
                
                if let description = state.dog.description
                {
                    DetailSection(title: .meetDog(state.dog.name)) { text(description) }
                }
                
                if let tips = state.dog.walkTips
                {
                    DetailSection(title: .walkingTips)
                    {
                        HStack(alignment: .top, spacing: 10)
                        {
                            Image("icn_paw_darkGreen").resizable().scaledToFit().frame(width: 20, height: 20).accessibilityHidden(true)
                            text(tips)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .sketchCard(fill: Colors.softYellow, seed: 27)
                    }
                }
                
                ReviewsScreen(
                    subject: .dog(state.dog.id),
                    name: state.dog.name,
                    lockedMessage: state.hasWalked ? nil : .reviewAfterWalking,
                    onLoad: onReviews
                )
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { if !state.session.isShelter { DogWalkBar(state: state, onWalk: onWalk, onDirections: onDirections) } }
        .detailScreen
        {
            if !state.session.isShelter
            {
                Button(action: onFavorite) { CircleIcon(systemName: state.isFavorite ? "heart.fill" : "heart", fill: state.isFavorite ? Colors.softOrange : .white) }
                    .buttonStyle(.plain)
                    .symbolEffect(.bounce, value: state.isFavorite)
                    .accessibilityLabel(state.isFavorite ? .removeFromFavourites : .addToFavourites)
            }
        }
        .onAppear { if state.dog.canWalk, !state.session.isShelter { state.manager.watch() } }
        .onDisappear { if state.dog.canWalk, !state.session.isShelter { state.manager.unwatch() } }
    }
    
    // MARK: - Sections
    private func text(_ value: String) -> some View
    {
        Text(value)
            .style(Styles.text2)
    }
}


// MARK: - Preview
#Preview { DogDetailView(state: DogDetailState()) }

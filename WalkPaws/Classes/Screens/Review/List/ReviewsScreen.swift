import SwiftUI

/// Lista de reseñas de un refugio o de un perro, con el botón para escribir la propia.
struct ReviewsScreen: View
{
    @StateObject var viewModel: ReviewsViewModel
    /// Si no se puede opinar todavía, explica por qué.
    let lockedMessage: LocalizedStringResource?
    
    
    // MARK: - Init
    init(subject: ReviewRequest.Subject, name: String, lockedMessage: LocalizedStringResource? = nil, onLoad: @escaping ([Review]) -> Void = { _ in })
    {
        _viewModel = StateObject(wrappedValue: ReviewsViewModel(subject: subject, name: name, onLoad: onLoad))
        self.lockedMessage = lockedMessage
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            ReviewsView(
                state: viewModel.state,
                lockedMessage: lockedMessage,
                onEdit: viewModel.edit,
                onProfile: viewModel.openProfile
            )
        }
        .task { await viewModel.load() }
    }
}


struct ReviewsView: View
{
    @ObservedObject var state: ReviewsState
    var lockedMessage: LocalizedStringResource? = nil
    var onEdit: () -> Void = {}
    var onProfile: (PublicProfile) -> Void = { _ in }
    
    
    // MARK: - Body
    var body: some View
    {
        DetailSection(title: .reviews)
        {
            if state.isLoading
            {
                ProgressView().tint(Colors.darkGreen).frame(maxWidth: .infinity)
            }
            else if state.hasError
            {
                message(.reviewsNotLoaded)
            }
            else
            {
                if !state.session.isShelter
                {
                    if let lockedMessage { message(lockedMessage) }
                    else { editButton }
                }
                
                if state.reviews.isEmpty { message(.noReviewsYet) }
                
                ForEach(state.reviews) { ReviewCard(state: state, review: $0, onProfile: onProfile) }
            }
        }
    }
    
    private func message(_ text: LocalizedStringResource) -> some View
    {
        Text(text)
            .style(Styles.detail1)
    }
    
    private var editButton: some View
    {
        Button(action: onEdit)
        {
            Label(state.myReview == nil ? .writeAReview : .editMyReview, systemImage: "pencil")
                .style(Styles.button)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .sketchCard(fill: Colors.softYellow, seed: 19)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .padding(.bottom, 6)
    }
}


// MARK: - Preview
#Preview { ReviewsView(state: ReviewsState()) }

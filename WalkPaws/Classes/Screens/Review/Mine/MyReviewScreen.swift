import SwiftUI

/// Si ya había opinado de este perro, abre su reseña para editarla.
struct MyReviewScreen: View
{
    @StateObject var viewModel: MyReviewViewModel
    
    
    // MARK: - Init
    init(dog: Dog)
    {
        _viewModel = StateObject(wrappedValue: MyReviewViewModel(dog: dog))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            MyReviewView(state: viewModel.state)
        }
        .task { await viewModel.load() }
    }
}


struct MyReviewView: View
{
    @ObservedObject var state: MyReviewState
    
    
    // MARK: - Body
    var body: some View
    {
        if state.hasLoaded { ReviewEditorScreen(subject: .dog(state.dog.id), name: state.dog.name, review: state.review) }
        else { ProgressView().tint(Colors.darkGreen).detailScreen() }
    }
}


// MARK: - Preview
#Preview { MyReviewView(state: MyReviewState()) }

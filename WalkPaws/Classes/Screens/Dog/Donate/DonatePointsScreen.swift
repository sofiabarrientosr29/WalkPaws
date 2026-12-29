import Supabase
import SwiftUI

/// Elegir cuántos puntos regalar a un perro.
struct DonatePointsScreen: View
{
    @StateObject var viewModel: DonatePointsViewModel
    
    
    // MARK: - Init
    init(dog: Dog)
    {
        _viewModel = StateObject(wrappedValue: DonatePointsViewModel(dog: dog))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            DonatePointsView(
                state: viewModel.state,
                onRetry: viewModel.loadBalance,
                onDonate: viewModel.confirmDonate,
                onClose: viewModel.pop
            )
        }
        .task { await viewModel.loadBalance() }
    }
}


struct DonatePointsView: View
{
    @ObservedObject var state: DonatePointsState
    var onRetry: () async -> Void = {}
    var onDonate: () -> Void = {}
    var onClose: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            VStack(spacing: 18)
            {
                DogPortrait(dog: state.dog, size: 120)
                
                content
            }
            .frame(maxWidth: .infinity)
            .padding(24)
            .padding(.top, 10)
        }
        .detailScreen(canSwipeBack: !state.isSending)
    }
    
    @ViewBuilder
    private var content: some View
    {
        if let donated = state.donated
        {
            title(.thankYou, .dogReceivedPoints(state.dog.name, donated.pointsText))
            PrimaryButton(title: .done) { onClose() }
        }
        else if state.hasError
        {
            title(.couldntLoad, .checkYourConnection)
            PrimaryButton(title: .tryAgain) { Task { await onRetry() } }
        }
        else if let balance = state.balance
        {
            if state.dog.operationLeft == 0
            {
                title(.achieved, .operationAlreadyCovered(state.dog.name))
                PrimaryButton(title: .gotIt) { onClose() }
            }
            else if balance > 0
            {
                title(.donateTo(state.dog.name), .youHave(balance.pointsText))
                PointsPicker(state: state, balance: min(balance, state.dog.operationLeft ?? balance))
                
                PrimaryButton(title: .donateAmount(state.points.pointsText), isLoading: state.isSending, action: onDonate)
            }
            else
            {
                title(.noPointsYet, .howToEarnPoints)
                PrimaryButton(title: .gotIt) { onClose() }
            }
        }
        else
        {
            ProgressView().tint(Colors.darkGreen).padding(.top, 30)
        }
    }
    
    private func title(_ title: LocalizedStringResource, _ message: LocalizedStringResource) -> some View
    {
        VStack(spacing: 4)
        {
            Text(title)
                .style(Styles.title3)
                .accessibilityAddTraits(.isHeader)
            
            Text(message)
                .style(Styles.text1)
        }
        .multilineTextAlignment(.center)
    }
}


// MARK: - Preview
#Preview { DonatePointsView(state: DonatePointsState()) }

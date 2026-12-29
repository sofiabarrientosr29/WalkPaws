import SwiftUI

struct RecoverScreen: View
{
    @StateObject var viewModel: RecoverViewModel
    
    
    // MARK: - Init
    init(email: String)
    {
        _viewModel = StateObject(wrappedValue: RecoverViewModel(email: email))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            RecoverView(
                state: viewModel.state,
                onSend: viewModel.sendCode
            )
        }
    }
}


struct RecoverView: View
{
    @ObservedObject var state: RecoverState
    var onSend: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        AuthScaffold(title: .recoverPassword, description: Text(.recoverInstructions))
        {
            VStack(spacing: 30)
            {
                AppTextField(placeholder: .email, icon: "icn_email", kind: .email, text: $state.email)
                PrimaryButton(title: .sendCode, isLoading: state.isLoading, action: onSend)
            }
        }
    }
}


// MARK: - Preview
#Preview { RecoverView(state: RecoverState()) }

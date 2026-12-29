import SwiftUI

struct ChangePasswordScreen: View
{
    @StateObject var viewModel: ChangePasswordViewModel
    
    
    // MARK: - Init
    init(email: String)
    {
        _viewModel = StateObject(wrappedValue: ChangePasswordViewModel(email: email))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            ChangePasswordView(
                state: viewModel.state,
                onSave: viewModel.save
            )
        }
    }
}


struct ChangePasswordView: View
{
    @ObservedObject var state: ChangePasswordState
    var onSave: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        AuthScaffold(title: .newPassword, description: Text(.enterNewPassword))
        {
            VStack(spacing: 12)
            {
                AppTextField(placeholder: .password, icon: "icn_lock", kind: .password, text: $state.password)
                AppTextField(placeholder: .confirmPassword, icon: "icn_lock", kind: .password, text: $state.passwordConfirmation)
                
                PrimaryButton(title: .confirm, isLoading: state.isLoading, action: onSave)
                    .padding(.top, 23)
            }
        }
    }
}


// MARK: - Preview
#Preview { ChangePasswordView(state: ChangePasswordState()) }

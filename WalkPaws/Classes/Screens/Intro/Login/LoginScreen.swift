import SwiftUI

struct LoginScreen: View
{
    @StateObject var viewModel = LoginViewModel()
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            LoginView(
                state: viewModel.state,
                onForgot: viewModel.forgot,
                onLogin: viewModel.login
            )
        }
    }
}


struct LoginView: View
{
    @ObservedObject var state: LoginState
    var onForgot: () -> Void = {}
    var onLogin: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        AuthScaffold(title: .helloAgain, description: Text(.loginSubtitle), drawing: .dogSit)
        {
            VStack(spacing: 16)
            {
                AppTextField(placeholder: .email, icon: "icn_email", kind: .email, text: $state.email)
                AppTextField(placeholder: .password, icon: "icn_lock", kind: .password, text: $state.password)
                
                Button(.forgotPassword, action: onForgot)
                    .font(Fonts.Manrope.semiBold(15))
                    .foregroundStyle(Colors.darkGreen)
                    .underline()
                    .frame(maxWidth: .infinity, minHeight: 34, alignment: .trailing)
                
                PrimaryButton(title: .logIn, isLoading: state.isLoading, action: onLogin)
            }
        }
    }
}


// MARK: - Preview
#Preview { LoginView(state: LoginState()) }

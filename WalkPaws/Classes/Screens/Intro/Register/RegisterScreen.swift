import SwiftUI

/// El registro de refugio crea la cuenta de la persona de contacto; los datos del refugio se piden después.
struct RegisterScreen: View
{
    @StateObject var viewModel: RegisterViewModel
    
    
    // MARK: - Init
    init(isShelter: Bool)
    {
        _viewModel = StateObject(wrappedValue: RegisterViewModel(isShelter: isShelter))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            RegisterView(
                state: viewModel.state,
                onRegister: viewModel.register
            )
        }
    }
}


struct RegisterView: View
{
    @ObservedObject var state: RegisterState
    var onRegister: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        AuthScaffold(
            title: state.isShelter ? .shelterAccount : .createAccount,
            description: state.isShelter ? Text(.shelterStepOne) : Text(.registerSubtitle),
            drawing: state.isShelter ? .hero : .dogWalk
        )
        {
            VStack(alignment: .leading, spacing: 14)
            {
                AppTextField(placeholder: .firstName, icon: "icn_user", text: $state.firstName)
                AppTextField(placeholder: .lastName, icon: "icn_user", text: $state.lastName)
                AppTextField(placeholder: .email, icon: "icn_email", kind: .email, text: $state.email)
                PhoneField(phone: $state.phone)
                AppTextField(placeholder: .password, icon: "icn_lock", kind: .password, text: $state.password)
                AppTextField(placeholder: .confirmPassword, icon: "icn_lock", kind: .password, text: $state.passwordConfirmation)
                
                termsButton
                
                PrimaryButton(title: state.isShelter ? .next : .signUp, isLoading: state.isLoading, action: onRegister)
                    .padding(.top, 10)
            }
        }
    }
    
    private var termsButton: some View
    {
        Button { state.isTermsAccepted.toggle() } label:
        {
            HStack(spacing: 6)
            {
                Image(state.isTermsAccepted ? "icn_square_fill" : "icn_square_empty")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                
                Text("\(Text(.acceptTerms)) \(Text(.privacyPolicy).font(Fonts.Manrope.bold(13)).underline())")
                    .font(Fonts.Manrope.regular(13))
                    .foregroundStyle(Colors.green)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(state.isTermsAccepted ? .isSelected : [])
    }
}


// MARK: - Preview
#Preview { RegisterView(state: RegisterState()) }

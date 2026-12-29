import SwiftUI

struct CodeScreen: View
{
    @StateObject var viewModel: CodeViewModel
    
    
    // MARK: - Init
    init(email: String)
    {
        _viewModel = StateObject(wrappedValue: CodeViewModel(email: email))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            CodeView(
                state: viewModel.state,
                onVerify: viewModel.verify,
                onResend: viewModel.resend
            )
        }
    }
}


struct CodeView: View
{
    @ObservedObject var state: CodeState
    var onVerify: () -> Void = {}
    var onResend: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        ZStack
        {
            AuthScaffold(title: .code, description: Text("\(Text(.enterCodeSentTo)) \(Text(verbatim: state.email).font(Fonts.Manrope.bold(16)))"))
            {
                VStack(spacing: 34)
                {
                    CodeField(code: $state.code)
                    PrimaryButton(title: .confirm, isLoading: state.isLoading, action: onVerify)
                }
            }
            
            // Al pie de la pantalla, lejos del botón principal. El teclado lo tapa.
            Button(action: onResend)
            {
                Text("\(Text(.codeNotReceived)) \(Text(.resendCode).font(Fonts.Manrope.bold(15)).underline())")
                    .style(Styles.body1)
                    .frame(minHeight: 44)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .disabled(state.isResending)
            .padding(.bottom, 70)
            .frame(maxHeight: .infinity, alignment: .bottom)
            .ignoresSafeArea(.keyboard)
        }
    }
}


// MARK: - Preview
#Preview { CodeView(state: CodeState()) }

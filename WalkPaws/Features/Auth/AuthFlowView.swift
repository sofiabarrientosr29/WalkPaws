import SwiftUI

/// Navegación de las pantallas de acceso.
struct AuthFlowView: View
{
    @State private var path: [AuthRoute] = []
    
    var body: some View
    {
        NavigationStack(path: $path)
        {
            IntroView(
                onStart: { path.append(.login) },
                onRegister: { path.append(.register) }
            )
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: AuthRoute.self)
            {
                route in
                destination(route).toolbar(.hidden, for: .navigationBar)
            }
        }
    }
    
    @ViewBuilder
    private func destination(_ route: AuthRoute) -> some View
    {
        switch route
        {
        case .login:
            LoginView(onRecoverPassword: { path.append(.recoverPassword(email: $0)) })
            
        case .register:
            RegisterView()
            
        case .recoverPassword(let email):
            RecoverPasswordView(email: email, onCodeSent: { path.append(.code(email: $0)) })
            
        case .code(let email):
            CodePasswordView(email: email, onVerified: { path.append(.changePassword(email: email)) })
            
        case .changePassword(let email):
            ChangePasswordView(email: email, onChanged: { path = [.login] })
        }
    }
}

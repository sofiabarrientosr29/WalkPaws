import SwiftUI

struct LoginView: View
{
    let onRecoverPassword: (String) -> Void
    
    @Environment(AppSession.self) private var session
    
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var alert: AppAlert?
    
    var body: some View
    {
        AuthScaffold(title: "Iniciar Sesión")
        {
            VStack(spacing: 0)
            {
                AppTextField(placeholder: "Correo electrónico", icon: "icn_email", kind: .email, text: $email)
                
                AppTextField(placeholder: "Contraseña", icon: "icn_lock", kind: .password, text: $password)
                    .padding(.top, 25)
                
                Button("Contraseña olvidada") { onRecoverPassword(email.trimmed) }
                    .font(Fonts.Manrope.semiBold(16))
                    .foregroundStyle(Colors.darkGreen)
                    .frame(maxWidth: .infinity, minHeight: 34, alignment: .trailing)
                    .padding(.top, 8)
                
                PrimaryButton(title: "Entrar", isLoading: isLoading, action: login)
                    .padding(.top, 25)
            }
        }
        .appAlert($alert)
    }
    
    private func login()
    {
        let email = email.trimmed.lowercased()
        let password = password.trimmed
        
        guard !email.isEmpty, !password.isEmpty else
        {
            alert = AppAlert(title: "Campos incompletos", message: "Por favor, rellena todos los campos.")
            return
        }
        
        guard EmailValidator.isValid(email) else
        {
            alert = AppAlert(title: "Email no válido", message: "Por favor, introduce un correo electrónico válido.")
            return
        }
        
        isLoading = true
        
        Task
        {
            defer { isLoading = false }
            
            do
            {
                try await AuthRequest.shared.login(email: email, password: password)
                session.didLogin()
            }
            catch is URLError
            {
                alert = AppAlert(title: "Sin conexión", message: "No se pudo conectar con el servidor. Inténtalo de nuevo.")
            }
            catch
            {
                alert = AppAlert(title: "Error", message: "Email o contraseña incorrectos.")
            }
        }
    }
}

#Preview { LoginView(onRecoverPassword: { _ in }).environment(AppSession()) }

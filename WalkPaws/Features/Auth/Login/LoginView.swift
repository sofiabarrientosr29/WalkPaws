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
        AuthScaffold(title: tr("¡Hola de nuevo!"), description: Text("Entra para seguir ayudando"), drawing: .dogSit)
        {
            VStack(spacing: 16)
            {
                AppTextField(placeholder: tr("Correo electrónico"), icon: "icn_email", kind: .email, text: $email)
                AppTextField(placeholder: tr("Contraseña"), icon: "icn_lock", kind: .password, text: $password)
                
                Button("Contraseña olvidada") { onRecoverPassword(email.trimmed) }
                    .font(Fonts.Manrope.semiBold(15))
                    .foregroundStyle(Colors.darkGreen)
                    .underline()
                    .frame(maxWidth: .infinity, minHeight: 34, alignment: .trailing)
                
                PrimaryButton(title: tr("Entrar"), isLoading: isLoading, action: login)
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
            alert = AppAlert(title: tr("Campos incompletos"), message: tr("Por favor, rellena todos los campos."))
            return
        }
        
        guard EmailValidator.isValid(email) else
        {
            alert = AppAlert(title: tr("Email no válido"), message: tr("Por favor, introduce un correo electrónico válido."))
            return
        }
        
        isLoading = true
        
        Task
        {
            defer { isLoading = false }
            
            do
            {
                try await AuthRequest.shared.login(email: email, password: password)
                await session.refresh()
            }
            catch is URLError
            {
                alert = AppAlert(title: tr("Sin conexión"), message: tr("No se pudo conectar con el servidor. Inténtalo de nuevo."))
            }
            catch
            {
                alert = AppAlert(title: tr("Error"), message: tr("Email o contraseña incorrectos."))
            }
        }
    }
}

#Preview { LoginView(onRecoverPassword: { _ in }).environment(AppSession()) }

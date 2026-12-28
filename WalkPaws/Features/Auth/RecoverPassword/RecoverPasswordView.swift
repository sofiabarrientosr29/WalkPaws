import SwiftUI

struct RecoverPasswordView: View
{
    let onCodeSent: (String) -> Void
    
    @State private var email: String
    @State private var isLoading = false
    @State private var alert: AppAlert?
    
    init(email: String, onCodeSent: @escaping (String) -> Void)
    {
        self.onCodeSent = onCodeSent
        _email = State(initialValue: email)
    }
    
    var body: some View
    {
        AuthScaffold(title: tr("Recuperar Contraseña"), description: Text("Introduce tu correo electrónico y te enviaremos un código para recuperar el acceso a tu cuenta"))
        {
            VStack(spacing: 30)
            {
                AppTextField(placeholder: tr("Correo electrónico"), icon: "icn_email", kind: .email, text: $email)
                PrimaryButton(title: tr("Enviar código"), isLoading: isLoading, action: sendCode)
            }
        }
        .appAlert($alert)
    }
    
    private func sendCode()
    {
        let email = email.trimmed.lowercased()
        
        guard !email.isEmpty else
        {
            alert = AppAlert(title: tr("Campos incompletos"), message: tr("Por favor, introduce tu correo electrónico."))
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
                try await AuthRequest.shared.sendRecoveryCode(email: email)
                onCodeSent(email)
            }
            catch
            {
                alert = AppAlert(title: tr("Error"), message: tr("Ha habido un problema al enviar el correo."))
            }
        }
    }
}

#Preview { RecoverPasswordView(email: "", onCodeSent: { _ in }) }

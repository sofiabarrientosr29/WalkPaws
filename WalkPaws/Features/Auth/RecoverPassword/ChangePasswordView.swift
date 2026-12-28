import SwiftUI

struct ChangePasswordView: View
{
    let email: String
    let onChanged: () -> Void
    
    @State private var password = ""
    @State private var passwordConfirmation = ""
    @State private var isLoading = false
    @State private var alert: AppAlert?
    
    var body: some View
    {
        AuthScaffold(title: tr("Nueva Contraseña"), description: Text("Introduce tu nueva contraseña para acceder a tu cuenta"))
        {
            VStack(spacing: 12)
            {
                AppTextField(placeholder: tr("Contraseña"), icon: "icn_lock", kind: .password, text: $password)
                AppTextField(placeholder: tr("Confirmar Contraseña"), icon: "icn_lock", kind: .password, text: $passwordConfirmation)
                
                PrimaryButton(title: tr("Confirmar"), isLoading: isLoading, action: changePassword)
                    .padding(.top, 23)
            }
        }
        .appAlert($alert)
    }
    
    private func changePassword()
    {
        let password = password.trimmed
        let confirmation = passwordConfirmation.trimmed
        
        guard !password.isEmpty, !confirmation.isEmpty else
        {
            alert = AppAlert(title: tr("Campos incompletos"), message: tr("Por favor, rellena todos los campos."))
            return
        }
        
        guard password == confirmation else
        {
            alert = AppAlert(title: tr("Contraseñas distintas"), message: tr("Las contraseñas no coinciden."))
            return
        }
        
        isLoading = true
        
        Task
        {
            defer { isLoading = false }
            
            do
            {
                try await AuthRequest.shared.changePassword(email: email, newPassword: password)
                
                alert = AppAlert(
                    title: tr("Contraseña cambiada"),
                    message: tr("Ya puedes iniciar sesión con tu nueva contraseña."),
                    onAccept: onChanged
                )
            }
            catch
            {
                alert = AppAlert(title: tr("Error"), message: tr("No se pudo cambiar la contraseña."))
            }
        }
    }
}

#Preview { ChangePasswordView(email: "hola@ejemplo.com", onChanged: {}) }

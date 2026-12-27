import SwiftUI

struct CodePasswordView: View
{
    let email: String
    let onVerified: () -> Void
    
    @State private var code = ""
    @State private var isLoading = false
    @State private var isResending = false
    @State private var alert: AppAlert?
    
    var body: some View
    {
        AuthScaffold(title: "Código", description: Text("Introduce el código enviado a \(Text(verbatim: email).font(Fonts.Manrope.bold(16)))"))
        {
            VStack(spacing: 0)
            {
                CodeField(code: $code)
                
                PrimaryButton(title: "Confirmar", isLoading: isLoading, action: verify)
                    .padding(.top, 30)
                
                VStack(spacing: 4)
                {
                    Text("¿No te ha llegado el código?")
                        .font(Fonts.Manrope.bold(17))
                        .foregroundStyle(Colors.lightGreen)
                    
                    Button("Reenviar código", action: resend)
                        .font(Fonts.Manrope.bold(15))
                        .foregroundStyle(Colors.darkGreen)
                        .disabled(isResending)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 16)
            }
        }
        .appAlert($alert)
    }
    
    private func verify()
    {
        guard code.count == CodeField.length else
        {
            alert = AppAlert(title: "Código incompleto", message: "Introduce los 5 números del código.")
            return
        }
        
        isLoading = true
        
        Task
        {
            defer { isLoading = false }
            
            do
            {
                try await AuthRequest.shared.verifyRecoveryCode(email: email, code: code)
                onVerified()
            }
            catch
            {
                alert = AppAlert(title: "Código incorrecto", message: "El código no es válido o ha caducado.")
            }
        }
    }
    
    private func resend()
    {
        isResending = true
        
        Task
        {
            defer { isResending = false }
            
            do
            {
                try await AuthRequest.shared.sendRecoveryCode(email: email)
                alert = AppAlert(title: "Código enviado", message: "Te hemos enviado un nuevo código.")
            }
            catch
            {
                alert = AppAlert(title: "Error", message: "Ha habido un problema al enviar el correo.")
            }
        }
    }
}

#Preview { CodePasswordView(email: "hola@ejemplo.com", onVerified: {}) }

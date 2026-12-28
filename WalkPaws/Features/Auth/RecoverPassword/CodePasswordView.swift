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
        ZStack
        {
            AuthScaffold(title: tr("Código"), description: Text("Introduce el código enviado a \(Text(verbatim: email).font(Fonts.Manrope.bold(16)))"))
            {
                VStack(spacing: 34)
                {
                    CodeField(code: $code)
                    PrimaryButton(title: tr("Confirmar"), isLoading: isLoading, action: verify)
                }
            }
            
            // Al pie de la pantalla, lejos del botón principal. El teclado lo tapa.
            Button(action: resend)
            {
                Text("¿No te ha llegado? \(Text("Reenviar código").font(Fonts.Manrope.bold(15)).underline())")
                    .font(Fonts.Manrope.medium(15))
                    .foregroundStyle(Colors.darkGreen)
                    .frame(minHeight: 44)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .disabled(isResending)
            .padding(.bottom, 70)
            .frame(maxHeight: .infinity, alignment: .bottom)
            .ignoresSafeArea(.keyboard)
        }
        .appAlert($alert)
    }
    
    private func verify()
    {
        guard code.count == CodeField.length else
        {
            alert = AppAlert(title: tr("Código incompleto"), message: tr("Introduce los 5 números del código."))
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
                alert = AppAlert(title: tr("Código incorrecto"), message: tr("El código no es válido o ha caducado."))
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
                alert = AppAlert(title: tr("Código enviado"), message: tr("Te hemos enviado un nuevo código."))
            }
            catch
            {
                alert = AppAlert(title: tr("Error"), message: tr("Ha habido un problema al enviar el correo."))
            }
        }
    }
}

#Preview { CodePasswordView(email: "hola@ejemplo.com", onVerified: {}) }

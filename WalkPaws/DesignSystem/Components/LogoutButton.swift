import SwiftUI

struct LogoutButton: View
{
    /// Motivo por el que ahora no se puede salir.
    var blocked: AppAlert?
    
    @Environment(AppSession.self) private var session
    
    @State private var isLoading = false
    @State private var alert: AppAlert?
    
    var body: some View
    {
        Button("Cerrar sesión")
        {
            alert = blocked ?? .confirm(tr("¿Cerrar sesión?"), message: tr("Podrás volver a entrar cuando quieras."), accept: tr("Cerrar sesión"), isDestructive: true, action: logout)
        }
        .font(Fonts.Manrope.bold(15))
        .foregroundStyle(Colors.gray)
        .underline()
        .disabled(isLoading)
        .appAlert($alert)
    }
    
    private func logout()
    {
        isLoading = true
        
        Task
        {
            defer { isLoading = false }
            
            do
            {
                try await AuthRequest.shared.logout()
                session.didLogout()
            }
            catch
            {
                print("ERROR LOGOUT:", error)
                alert = AppAlert(title: tr("Error"), message: tr("No se pudo cerrar la sesión. Inténtalo de nuevo."))
            }
        }
    }
}

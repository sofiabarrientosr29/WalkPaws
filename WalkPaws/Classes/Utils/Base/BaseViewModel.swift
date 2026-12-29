import Combine
import SwiftUI

/// Base de los ViewModel: abre y cierra pantallas y enseña alertas.
@MainActor
class BaseViewModel: ObservableObject
{
    let uiState: UIState
    var cancellables: Set<AnyCancellable> = []
    
    
    // MARK: - Init
    /// Las secciones del contenedor comparten su `uiState`; el resto de pantallas crea el suyo.
    init(_ uiState: UIState? = nil)
    {
        self.uiState = uiState ?? UIState()
    }
    
    
    // MARK: - Navigation
    /// `remove` son las pantallas que se quitan de debajo: con `.max` solo queda la nueva.
    func push(_ screen: some View, remove: Int = 0)
    {
        NavigationManager.shared.push(screen, remove: remove)
    }
    
    /// Cierra esta pantalla. Si ya no está abierta, no hace nada.
    func pop()
    {
        uiState.isClosed = true
    }
    
    
    // MARK: - Alerts
    func showAlert(title: LocalizedStringResource, text: LocalizedStringResource, onAccept: (() -> Void)? = nil)
    {
        uiState.alert = AppAlert(title: title, message: text, onAccept: onAccept)
    }
    
    func showAlert(_ alert: AppAlert)
    {
        uiState.alert = alert
    }
    
    /// El texto sale del propio error, salvo que la pantalla ponga el suyo. Sin internet siempre se avisa de eso.
    func showError(_ error: Error, title: LocalizedStringResource, text: LocalizedStringResource? = nil)
    {
        let error = AppError(error)
        showAlert(title: title, text: error.code == .noInternet ? error.text : text ?? error.text)
    }
}

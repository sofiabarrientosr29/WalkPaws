import Foundation
import Observation

/// Decide qué parte de la app se muestra: splash, acceso o contenido principal.
@Observable
final class AppSession
{
    enum Phase
    {
        case splash
        case auth
        case main
    }
    
    private(set) var phase: Phase = .splash
    
    func start() async
    {
        try? await Task.sleep(for: .seconds(2))
        
        phase = await AuthRequest.shared.hasSession() ? .main : .auth
    }
    
    func didLogin()
    {
        phase = .main
    }
    
    func didLogout()
    {
        phase = .auth
    }
}

import Foundation
import Observation

/// Decide qué parte de la app se muestra según la sesión y el tipo de cuenta.
@Observable
final class AppSession
{
    enum Phase
    {
        case splash
        case auth
        case main
        /// Refugio aprobado, con su propia zona.
        case shelter
        /// Quiere ser refugio y le falta enviar los datos o que se revisen.
        case shelterApplication
    }
    
    private(set) var phase: Phase = .splash
    
    var isShelter: Bool { phase == .shelter }
    
    func start() async
    {
        async let wait: Void? = try? Task.sleep(for: .seconds(2))
        
        let next = await nextPhase()
        _ = await wait
        phase = next
    }
    
    /// Después de entrar, registrarse o cambiar el tipo de cuenta.
    func refresh() async
    {
        phase = await nextPhase()
    }
    
    func didLogout()
    {
        phase = .auth
        VisitReminders.clear()
    }
    
    private func nextPhase() async -> Phase
    {
        guard await AuthRequest.shared.hasSession() else { return .auth }
        
        switch await AuthRequest.shared.accountKind()
        {
        case .user: return .main
        case .shelter: return .shelter
        case .applicant: return .shelterApplication
        }
    }
}

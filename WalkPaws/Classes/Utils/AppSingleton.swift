import Foundation
import Observation

/// La sesión: quién ha entrado y qué parte de la app le toca.
@MainActor
@Observable
final class AppSingleton
{
    enum Phase
    {
        case splash, intro, container, application
    }
    
    static let shared = AppSingleton()
    
    private(set) var phase = Phase.splash
    private(set) var userType: UserType?
    
    var isShelter: Bool { userType == .shelter }
    
    
    // MARK: - Methods
    /// Al abrir la app: da tiempo a que el perro abra los ojos y guiñe uno.
    func start() async
    {
        async let wait: Void? = try? Task.sleep(for: .seconds(2.4))
        let type = await getUserType()
        
        _ = await wait
        open(type)
    }
    
    /// Después de entrar, registrarse o cambiar el tipo de cuenta.
    func refresh() async
    {
        open(await getUserType())
    }
    
    func didLogout()
    {
        ReminderManager.clear()
        open(nil)
    }
    
    private func getUserType() async -> UserType?
    {
        await AuthRequest().hasSession() ? await AuthRequest().getUserType() : nil
    }
    
    private func open(_ type: UserType?)
    {
        let next: Phase = switch type
        {
        case nil: .intro
        case UserType.applicant?: .application
        default: .container
        }
        
        guard next != phase || type != userType else { return }
        
        reset()
        userType = type
        phase = next
    }
    
    /// Cada cuenta empieza de cero: así no queda nada de la anterior.
    private func reset()
    {
        NavigationManager.reset()
        VisitManager.reset()
        ShelterManager.reset()
        NoticeManager.reset()
        MessageManager.reset()
        WalkManager.reset()
    }
}

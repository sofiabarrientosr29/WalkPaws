import SwiftUI

/// Cambia entre las partes de la app según la sesión.
struct RootView: View
{
    private let session = AppSingleton.shared
    
    
    // MARK: - Body
    var body: some View
    {
        Group
        {
            switch session.phase
            {
            case .splash: SplashScreen()
            case .intro: IntroScreen()
            case .container: ContainerScreen().id(session.userType?.id)
            case .application: ApplicationScreen()
            }
        }
        .animation(.easeInOut(duration: 0.3), value: session.phase)
    }
}

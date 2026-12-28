import SwiftUI

struct RootView: View
{
    @Environment(AppSession.self) private var session
    
    var body: some View
    {
        Group
        {
            switch session.phase
            {
            case .splash: SplashView()
            case .auth: AuthFlowView()
            case .main: MainView()
            case .shelter: ShelterMainView()
            case .shelterApplication: ShelterApplicationView()
            }
        }
        .animation(.easeInOut(duration: 0.3), value: session.phase)
        .task { await session.start() }
    }
}

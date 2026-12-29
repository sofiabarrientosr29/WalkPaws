import Combine
import SwiftUI

class SplashViewModel: BaseViewModel
{
    @Published var state = SplashState()
    
    
    // MARK: - Methods
    /// `isStill` es para quien ha pedido menos movimiento: sale ya con el guiño.
    func onAppear(isStill: Bool) async
    {
        async let start: Void = AppSingleton.shared.start()
        
        if isStill
        {
            state.isShown = true
            state.face = .wink
        }
        else { await wakeUp() }
        
        await start
    }
    
    /// El perro aparece dormido, abre los dos ojos y guiña uno.
    private func wakeUp() async
    {
        withAnimation(.spring(duration: 0.6, bounce: 0.45)) { state.isShown = true }
        
        try? await Task.sleep(for: .seconds(0.6))
        withAnimation(.spring(duration: 0.3, bounce: 0.3)) { state.face = .awake }
        
        try? await Task.sleep(for: .seconds(0.9))
        withAnimation(.easeInOut(duration: 0.16)) { state.face = .wink }
    }
}

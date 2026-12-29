import SwiftUI

extension View
{
    /// Para guardar vistas distintas en una misma lista.
    var any: AnyView { AnyView(self) }
    
    /// Solo la primera vez que aparece, no al volver de otra pantalla.
    func onFirstAppear(_ action: @escaping () -> Void) -> some View
    {
        modifier(FirstAppear(action: action))
    }
}

private struct FirstAppear: ViewModifier
{
    let action: () -> Void
    
    @State private var hasAppeared = false
    
    func body(content: Content) -> some View
    {
        content.onAppear
        {
            guard !hasAppeared else { return }
            hasAppeared = true
            action()
        }
    }
}

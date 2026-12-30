import SwiftUI

extension Image
{
    /// Icono de `Assets.xcassets/Icons` a su tamaño. El color se pone con `foregroundStyle`.
    func iconSize(_ size: CGFloat) -> some View
    {
        resizable().scaledToFit().frame(width: size, height: size)
    }
}

extension View
{
    /// Da un saltito cada vez que cambia el valor.
    func bounce(_ value: some Equatable) -> some View
    {
        phaseAnimator([1, 1.25], trigger: value)
        {
            view, scale in
            view.scaleEffect(scale)
        }
        animation: { _ in .spring(duration: 0.25, bounce: 0.5) }
    }
}

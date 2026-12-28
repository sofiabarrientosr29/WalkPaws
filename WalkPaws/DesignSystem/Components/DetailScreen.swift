import SwiftUI

extension View
{
    /// Pantalla entera con el botón de volver arriba. `onBack` permite preguntar antes de salir.
    func detailScreen(canSwipeBack: Bool = true, onBack: (() -> Void)? = nil) -> some View
    {
        detailScreen(canSwipeBack: canSwipeBack, onBack: onBack) { EmptyView() }
    }
    
    func detailScreen<Trailing: View>(canSwipeBack: Bool = true, onBack: (() -> Void)? = nil, @ViewBuilder trailing: () -> Trailing) -> some View
    {
        modifier(DetailScreen(canSwipeBack: canSwipeBack, onBack: onBack, trailing: trailing()))
    }
}

private struct DetailScreen<Trailing: View>: ViewModifier
{
    let canSwipeBack: Bool
    let onBack: (() -> Void)?
    let trailing: Trailing
    
    @Environment(\.dismiss) private var dismiss
    
    func body(content: Content) -> some View
    {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .safeAreaInset(edge: .top, spacing: 0)
            {
                HStack
                {
                    Button { if let onBack { onBack() } else { dismiss() } } label: { CircleIcon(systemName: "arrow.left") }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Atrás")
                    
                    Spacer()
                    trailing
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 6)
                .background { Colors.beis.ignoresSafeArea(edges: .top) }
            }
            .background(Colors.beis)
            .toolbar(.hidden, for: .navigationBar)
            .onAppear { BackSwipe.isEnabled = canSwipeBack }
            .onChange(of: canSwipeBack) { BackSwipe.isEnabled = canSwipeBack }
    }
}

/// Icono redondo dibujado, para los botones de arriba.
struct CircleIcon: View
{
    let systemName: String
    var fill = Color.white
    
    var body: some View
    {
        Image(systemName: systemName)
            .font(.system(size: 16, weight: .bold))
            .foregroundStyle(Colors.darkGreen)
            .frame(width: 44, height: 44)
            .sketchCard(fill: fill, radius: 22, seed: 7, offset: 0)
            .contentShape(.circle)
    }
}

/// Sin la barra de iOS se pierde el gesto de volver deslizando desde el borde: aquí se recupera.
enum BackSwipe
{
    static var isEnabled = true
}

extension UINavigationController: @retroactive UIGestureRecognizerDelegate
{
    override open func viewDidLoad()
    {
        super.viewDidLoad()
        interactivePopGestureRecognizer?.delegate = self
        interactiveContentPopGestureRecognizer?.isEnabled = false
    }
    
    public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool
    {
        viewControllers.count > 1 && BackSwipe.isEnabled
    }
}

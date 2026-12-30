import SwiftUI

extension View
{
    /// Pantalla entera con el botón de volver arriba. `onBack` permite preguntar antes de salir.
    /// Con `isFloating` el botón va encima de la portada, que llega hasta arriba.
    func detailScreen(canSwipeBack: Bool = true, isFloating: Bool = false, onBack: (() -> Void)? = nil) -> some View
    {
        detailScreen(canSwipeBack: canSwipeBack, isFloating: isFloating, onBack: onBack) { EmptyView() }
    }
    
    /// `center` queda en medio, entre el botón de volver y los de la derecha.
    func detailScreen<Trailing: View>(canSwipeBack: Bool = true, isFloating: Bool = false, center: AnyView? = nil, onBack: (() -> Void)? = nil, @ViewBuilder trailing: () -> Trailing) -> some View
    {
        modifier(DetailScreen(canSwipeBack: canSwipeBack, isFloating: isFloating, center: center, onBack: onBack, trailing: trailing()))
    }
}

private struct DetailScreen<Trailing: View>: ViewModifier
{
    let canSwipeBack: Bool
    let isFloating: Bool
    let center: AnyView?
    let onBack: (() -> Void)?
    let trailing: Trailing
    
    @Environment(\.dismiss) private var dismiss
    /// La portada ya ha quedado arriba, fuera de la vista.
    @State private var isCoverHidden = false
    
    func body(content: Content) -> some View
    {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onScrollGeometryChange(for: Bool.self, of: { $0.contentOffset.y > 150 }) { isCoverHidden = $1 }
            .ignoresSafeArea(edges: isFloating ? .top : [])
            .safeAreaInset(edge: .top, spacing: 0) { if !isFloating { bar } }
            .overlay(alignment: .top) { if isFloating { bar } }
            .background(Colors.beis)
            .toolbar(.hidden, for: .navigationBar)
            .onAppear { BackSwipe.isEnabled = canSwipeBack }
            .onChange(of: canSwipeBack) { BackSwipe.isEnabled = canSwipeBack }
    }
    
    private var bar: some View
    {
        HStack
        {
            Button { if let onBack { onBack() } else { dismiss() } } label: { CircleIcon(icon: .icnArrowLeft) }
                .buttonStyle(.plain)
                .accessibilityLabel(.back)
            
            Spacer()
            trailing
        }
        .frame(maxWidth: .infinity)
        .overlay(alignment: .top) { center.padding(.horizontal, 54) }
        .padding(.bottom, center == nil ? 0 : 26)
        .padding(.horizontal, 20)
        .padding(.vertical, 6)
        .background
        {
            ZStack
            {
                // Sobre la portada, un velo claro para que se lea la hora.
                if isFloating { LinearGradient(colors: [Colors.beis.opacity(0.85), Colors.beis.opacity(0)], startPoint: .top, endPoint: .bottom) }
                Colors.beis.opacity(!isFloating || isCoverHidden ? 1 : 0)
            }
            .ignoresSafeArea(edges: .top)
            .allowsHitTesting(false)
            .animation(.easeInOut(duration: 0.2), value: isCoverHidden)
        }
    }
}

/// Icono redondo dibujado, para los botones de arriba.
struct CircleIcon: View
{
    let icon: ImageResource
    var fill = Color.white
    
    var body: some View
    {
        Image(icon)
            .iconSize(21)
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

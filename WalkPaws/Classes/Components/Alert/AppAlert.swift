import SwiftUI

struct AppAlert: Identifiable
{
    struct Action: Identifiable
    {
        enum Style { case main, destructive, cancel }
        
        let id = UUID()
        let title: LocalizedStringResource
        var style: Style = .main
        var handler: () -> Void = {}
    }
    
    let id = UUID()
    let title: LocalizedStringResource
    let message: LocalizedStringResource
    var image: DoodleArt.Drawing = .dogSearch
    var onAccept: (() -> Void)?
    /// Sin acciones propias solo sale "Aceptar".
    var actions: [Action] = []
    
    /// Pregunta con un botón para seguir y otro para echarse atrás.
    static func confirm(_ title: LocalizedStringResource, message: LocalizedStringResource, accept: LocalizedStringResource, cancel: LocalizedStringResource = .goBack, isDestructive: Bool = false, action: @escaping () -> Void) -> AppAlert
    {
        AppAlert(title: title, message: message, image: .dogSit, actions: [
            Action(title: accept, style: isDestructive ? .destructive : .main, handler: action),
            Action(title: cancel, style: .cancel)
        ])
    }
    
    static func deletePost(_ action: @escaping () -> Void) -> AppAlert
    {
        .confirm(.deletePostQuestion, message: .deletePostInfo, accept: .delete, isDestructive: true, action: action)
    }
}

extension View
{
    /// Alerta animada de la app. Tapa toda la pantalla, también encima de una hoja.
    func appAlert(_ alert: Binding<AppAlert?>) -> some View
    {
        modifier(AppAlertModifier(alert: alert))
    }
}

private struct AppAlertModifier: ViewModifier
{
    @Binding var alert: AppAlert?
    
    @State private var shown: AppAlert?
    @State private var chosen: (() -> Void)?
    
    func body(content: Content) -> some View
    {
        content
            .onChange(of: alert?.id, initial: true) { withoutAnimation { shown = alert } }
            .fullScreenCover(item: $shown, onDismiss: finish)
            {
                item in
                AppAlertView(alert: item)
                {
                    chosen = $0
                    withoutAnimation { alert = nil; shown = nil }
                }
                .presentationBackground(.clear)
            }
    }
    
    /// La acción espera a que la alerta se cierre, porque puede abrir otra pantalla.
    private func finish()
    {
        let action = chosen
        chosen = nil
        action?()
    }
    
    /// La alerta trae su propia animación: se quita la de iOS.
    private func withoutAnimation(_ change: () -> Void)
    {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction, change)
    }
}

private struct AppAlertView: View
{
    let alert: AppAlert
    let onClose: (@escaping () -> Void) -> Void
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isVisible = false
    @State private var isClosing = false
    
    private var actions: [AppAlert.Action]
    {
        alert.actions.isEmpty ? [AppAlert.Action(title: .ok, handler: alert.onAccept ?? {})] : alert.actions
    }
    
    var body: some View
    {
        ZStack
        {
            Colors.darkGreen
                .opacity(isVisible ? 0.45 : 0)
                .ignoresSafeArea()
                .accessibilityHidden(true)
            
            card
                .scaleEffect(isVisible || reduceMotion ? 1 : 0.6)
                .offset(y: isVisible || reduceMotion ? 0 : 60)
                .opacity(isVisible ? 1 : 0)
        }
        .accessibilityAddTraits(.isModal)
        .onAppear { withAnimation(.spring(duration: 0.45, bounce: 0.4)) { isVisible = true } }
    }
    
    private var card: some View
    {
        VStack(spacing: 14)
        {
            DoodleArt(alert.image).frame(height: 110)
            
            Text(alert.title)
                .style(Styles.number)
                .accessibilityAddTraits(.isHeader)
            
            Text(alert.message)
                .style(Styles.text1)
            
            VStack(spacing: 10) { ForEach(actions) { button($0) } }
                .padding(.top, 4)
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .padding(22)
        .sketchCard(fill: Colors.beis, lineWidth: 2.2, radius: 28, seed: 21, offset: 0)
        .frame(maxWidth: 340)
        .padding(.horizontal, 28)
    }
    
    private func button(_ action: AppAlert.Action) -> some View
    {
        let isCancel = action.style == .cancel
        
        return Button { close(action) } label:
        {
            Text(action.title)
                .font(Fonts.Manrope.bold(17))
                .foregroundStyle(isCancel ? Colors.darkGreen : Colors.beis)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, 12)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .sketchCard(
                    fill: isCancel ? .white : action.style == .destructive ? Colors.orange : Colors.darkGreen,
                    stroke: Colors.darkGreen,
                    seed: UInt64(action.title.key.count + 3),
                    offset: isCancel ? 2 : 0
                )
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
    
    private func close(_ action: AppAlert.Action)
    {
        guard !isClosing else { return }
        isClosing = true
        
        withAnimation(.easeIn(duration: 0.18)) { isVisible = false } completion: { onClose(action.handler) }
    }
}

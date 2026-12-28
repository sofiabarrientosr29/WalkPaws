import SwiftUI

/// Estructura común de las pantallas de acceso: paisaje dibujado, botón atrás, dibujo y títulos.
struct AuthScaffold<Content: View>: View
{
    let title: String
    var description: Text?
    var drawing: DoodleArt.Drawing = .leash
    @ViewBuilder let content: Content
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View
    {
        ScrollView
        {
            VStack(spacing: 0)
            {
                DoodleArt(drawing)
                    .frame(height: 150)
                    .padding(.top, 10)
                
                Text(title)
                    .font(Fonts.hand(32))
                    .foregroundStyle(Colors.darkGreen)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 12)
                
                description?
                    .font(Fonts.Manrope.medium(16))
                    .foregroundStyle(Colors.green)
                    .padding(.top, 4)
                
                content.padding(.top, 22)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 28)
            .padding(.bottom, 40)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
        .statusBarShade()
        .overlay(alignment: .topLeading)
        {
            Button { dismiss() } label: { CircleIcon(systemName: "arrow.left") }
                .buttonStyle(.plain)
                .padding(.leading, 20)
                .padding(.top, 6)
                .accessibilityLabel("Atrás")
        }
        .background { AuthBackground() }
        .onAppear { BackSwipe.isEnabled = true }
    }
}

extension View
{
    /// Tapa lo que se desliza por debajo de la hora y la batería.
    func statusBarShade() -> some View
    {
        safeAreaInset(edge: .top, spacing: 0)
        {
            Colors.beis.frame(height: 1).background(Colors.beis, ignoresSafeAreaEdges: .top)
        }
    }
}

/// Papel con dos colinas dibujadas y unas huellas que las suben.
struct AuthBackground: View
{
    var body: some View
    {
        GeometryReader
        {
            proxy in
            let size = proxy.size
            
            ZStack
            {
                Colors.beis
                
                Hill(start: 0.86, peak: 0.77, end: 0.83).fill(Colors.superLightGreen)
                Hill(start: 0.9, peak: 0.96, end: 0.87).fill(Colors.leaf)
                HillLine(start: 0.895, peak: 0.955, end: 0.865).stroke(Colors.darkGreen, style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
                
                ForEach(0..<4, id: \.self)
                {
                    let step = CGFloat($0)
                    
                    Image(systemName: "pawprint.fill")
                        .font(.system(size: 15))
                        .foregroundStyle(Colors.lightGreenFooter.opacity(0.6))
                        .rotationEffect(.degrees(65))
                        .position(x: size.width * (0.14 + step * 0.11), y: size.height * (0.965 - step.truncatingRemainder(dividingBy: 2) * 0.014))
                }
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

/// Alturas de 0 (arriba) a 1 (abajo).
private struct HillLine: Shape
{
    let start, peak, end: CGFloat
    
    func path(in rect: CGRect) -> Path
    {
        Path
        {
            $0.move(to: CGPoint(x: -4, y: rect.height * start))
            $0.addCurve(
                to: CGPoint(x: rect.width + 4, y: rect.height * end),
                control1: CGPoint(x: rect.width * 0.3, y: rect.height * peak),
                control2: CGPoint(x: rect.width * 0.65, y: rect.height * peak)
            )
        }
    }
}

private struct Hill: Shape
{
    let start, peak, end: CGFloat
    
    func path(in rect: CGRect) -> Path
    {
        var path = HillLine(start: start, peak: peak, end: end).path(in: rect)
        path.addLine(to: CGPoint(x: rect.width + 4, y: rect.height))
        path.addLine(to: CGPoint(x: -4, y: rect.height))
        path.closeSubpath()
        return path
    }
}

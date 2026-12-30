import SwiftUI

/// El perro del logo de WalkPaws, dibujado para que pueda abrir los ojos y guiñar uno. Es el mismo del icono de la app.
struct DogLogo: View
{
    enum Face { case asleep, awake, wink }
    
    var face = Face.wink
    
    var body: some View
    {
        ZStack
        {
            LogoShape.tongue.stroke(Colors.darkGreen, style: LogoShape.line(15))
            LogoShape.tongueLine.fill(Colors.darkGreen)
            LogoShape.mouth.stroke(Colors.darkGreen, style: LogoShape.line(14))
            LogoShape.whiskers.fill(Colors.darkGreen)
            LogoShape.nose.fill(Colors.darkGreen)
            LogoShape.ear.fill(Colors.darkGreen)
            
            LogoEye(isOpen: face != .asleep, color: Colors.orange)
            {
                LogoShape.pin.fill(Colors.orange, style: FillStyle(eoFill: true)).frame(width: 110, height: 144)
            }
            .position(x: 113, y: 211)
            
            LogoEye(isOpen: face == .awake, color: Colors.darkGreen)
            {
                Ellipse().fill(Colors.darkGreen).frame(width: 48, height: 56)
            }
            .position(x: 322, y: 212)
        }
        .offset(x: -LogoShape.origin.x, y: -LogoShape.origin.y)
        .frame(width: LogoShape.size.width, height: LogoShape.size.height, alignment: .topLeading)
        .modifier(LogoScale())
        .accessibilityHidden(true)
    }
}


// MARK: - Eye
private struct LogoEye<OpenEye: View>: View
{
    let isOpen: Bool
    let color: Color
    @ViewBuilder let openEye: OpenEye
    
    var body: some View
    {
        ZStack
        {
            openEye
                .scaleEffect(y: isOpen ? 1 : 0.1)
                .opacity(isOpen ? 1 : 0)
            
            LogoShape.closedEye
                .stroke(color, style: LogoShape.line(11))
                .frame(width: 50, height: 26)
                .scaleEffect(y: isOpen ? 0.2 : 1)
                .opacity(isOpen ? 0 : 1)
        }
    }
}


// MARK: - Scale
/// Las piezas usan las medidas del dibujo original; esto las ajusta al espacio que haya.
private struct LogoScale: ViewModifier
{
    func body(content: Content) -> some View
    {
        Color.clear
            .aspectRatio(LogoShape.size.width / LogoShape.size.height, contentMode: .fit)
            .overlay
            {
                GeometryReader
                {
                    content
                        .scaleEffect($0.size.width / LogoShape.size.width, anchor: .topLeading)
                }
            }
    }
}


// MARK: - Shapes
private enum LogoShape
{
    static let origin = CGPoint(x: 58, y: 98)
    static let size = CGSize(width: 424, height: 351)
    
    static func line(_ width: CGFloat) -> StrokeStyle { StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round) }
    
    static let ear = path
    {
        $0.move(to: CGPoint(x: 316, y: 122))
        $0.addCurve(to: CGPoint(x: 326, y: 102), control1: CGPoint(x: 300, y: 112), control2: CGPoint(x: 308, y: 103))
        $0.addCurve(to: CGPoint(x: 479, y: 232), control1: CGPoint(x: 408, y: 97), control2: CGPoint(x: 476, y: 158))
        $0.addCurve(to: CGPoint(x: 434, y: 293), control1: CGPoint(x: 480, y: 272), control2: CGPoint(x: 460, y: 294))
        $0.addCurve(to: CGPoint(x: 394, y: 244), control1: CGPoint(x: 408, y: 291), control2: CGPoint(x: 400, y: 268))
        $0.addCurve(to: CGPoint(x: 316, y: 122), control1: CGPoint(x: 384, y: 196), control2: CGPoint(x: 364, y: 154))
    }
    
    static let nose = path
    {
        $0.move(to: CGPoint(x: 235, y: 253))
        $0.addCurve(to: CGPoint(x: 287, y: 278), control1: CGPoint(x: 268, y: 253), control2: CGPoint(x: 287, y: 260))
        $0.addCurve(to: CGPoint(x: 235, y: 322), control1: CGPoint(x: 287, y: 302), control2: CGPoint(x: 262, y: 322))
        $0.addCurve(to: CGPoint(x: 183, y: 278), control1: CGPoint(x: 208, y: 322), control2: CGPoint(x: 183, y: 302))
        $0.addCurve(to: CGPoint(x: 235, y: 253), control1: CGPoint(x: 183, y: 260), control2: CGPoint(x: 202, y: 253))
    }
    
    static let mouth = path
    {
        $0.move(to: CGPoint(x: 99, y: 341))
        $0.addCurve(to: CGPoint(x: 235, y: 320), control1: CGPoint(x: 136, y: 390), control2: CGPoint(x: 222, y: 384))
        $0.addCurve(to: CGPoint(x: 371, y: 341), control1: CGPoint(x: 248, y: 384), control2: CGPoint(x: 334, y: 390))
    }
    
    static let tongue = path
    {
        $0.move(to: CGPoint(x: 176, y: 376))
        $0.addCurve(to: CGPoint(x: 235, y: 439), control1: CGPoint(x: 176, y: 415), control2: CGPoint(x: 201, y: 439))
        $0.addCurve(to: CGPoint(x: 293, y: 376), control1: CGPoint(x: 268, y: 439), control2: CGPoint(x: 293, y: 415))
    }
    
    static let tongueLine = path
    {
        $0.move(to: CGPoint(x: 227, y: 330))
        $0.addLine(to: CGPoint(x: 230, y: 390))
        $0.addQuadCurve(to: CGPoint(x: 239, y: 390), control: CGPoint(x: 234.5, y: 400))
        $0.addLine(to: CGPoint(x: 242, y: 330))
        $0.closeSubpath()
    }
    
    static let whiskers = path
    {
        for center in [CGPoint(x: 114, y: 313), CGPoint(x: 147, y: 310), CGPoint(x: 322, y: 310), CGPoint(x: 356, y: 314)]
        {
            $0.addEllipse(in: CGRect(x: center.x - 8, y: center.y - 8, width: 16, height: 16))
        }
    }
    
    /// El ojo izquierdo: un icono de localización con su círculo vacío dentro.
    static let pin = path
    {
        $0.move(to: CGPoint(x: 51, y: 142))
        $0.addCurve(to: CGPoint(x: 0, y: 55), control1: CGPoint(x: 28, y: 119), control2: CGPoint(x: 0, y: 82))
        $0.addArc(center: CGPoint(x: 55, y: 55), radius: 55, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
        $0.addCurve(to: CGPoint(x: 59, y: 142), control1: CGPoint(x: 110, y: 82), control2: CGPoint(x: 82, y: 119))
        $0.addQuadCurve(to: CGPoint(x: 51, y: 142), control: CGPoint(x: 55, y: 146))
        $0.closeSubpath()
        $0.addEllipse(in: CGRect(x: 29, y: 29, width: 51, height: 51))
    }
    
    static let closedEye = path
    {
        $0.move(to: CGPoint(x: 1, y: 22))
        $0.addCurve(to: CGPoint(x: 49, y: 26), control1: CGPoint(x: 9, y: -1), control2: CGPoint(x: 40, y: -2))
    }
    
    private static func path(_ draw: (inout Path) -> Void) -> Path { Path(draw) }
}

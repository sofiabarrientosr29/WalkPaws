import SwiftUI

/// El perro de WalkPaws, dibujado para que pueda abrir los ojos y guiñar uno. Es el mismo del icono de la app.
struct DogLogo: View
{
    enum Face { case asleep, awake, wink }
    
    var face = Face.wink
    
    var body: some View
    {
        ZStack
        {
            LogoShape.tongue.fill(Colors.coral)
            LogoShape.tongue.stroke(Colors.darkGreen, style: LogoShape.line(14))
            LogoShape.tongueLine.stroke(Colors.darkGreen, style: LogoShape.line(9))
            LogoShape.mouth.stroke(Colors.darkGreen, style: LogoShape.line(14))
            LogoShape.whiskers.fill(Colors.darkGreen)
            LogoShape.nose.fill(Colors.darkGreen)
            LogoShape.shine.fill(.white.opacity(0.35))
            LogoShape.ear.fill(Colors.darkGreen)
            LogoShape.pin.fill(Colors.orange)
            
            LogoEye(isOpen: face != .asleep, closedColor: Colors.beis).position(x: 113, y: 194)
            LogoEye(isOpen: face == .awake, closedColor: Colors.darkGreen).position(x: 322, y: 212)
        }
        .offset(x: -LogoShape.origin.x, y: -LogoShape.origin.y)
        .frame(width: LogoShape.size.width, height: LogoShape.size.height, alignment: .topLeading)
        .modifier(LogoScale())
        .accessibilityHidden(true)
    }
}


// MARK: - Eye
private struct LogoEye: View
{
    let isOpen: Bool
    let closedColor: Color
    
    var body: some View
    {
        ZStack
        {
            ZStack
            {
                Circle().fill(.white)
                Circle().stroke(Colors.darkGreen, lineWidth: 8)
                Circle().fill(Colors.darkGreen).frame(width: 27, height: 27)
                Circle().fill(.white).frame(width: 9, height: 9).offset(x: 5, y: -5)
            }
            .frame(width: 50, height: 50)
            .scaleEffect(y: isOpen ? 1 : 0.08)
            .opacity(isOpen ? 1 : 0)
            
            LogoShape.closedEye
                .stroke(closedColor, style: LogoShape.line(11))
                .frame(width: 48, height: 24)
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
    static let origin = CGPoint(x: 48, y: 92)
    static let size = CGSize(width: 441, height: 361)
    
    static func line(_ width: CGFloat) -> StrokeStyle { StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round) }
    
    static let pin = path
    {
        $0.move(to: CGPoint(x: 113, y: 283))
        $0.addCurve(to: CGPoint(x: 58, y: 194), control1: CGPoint(x: 96, y: 262), control2: CGPoint(x: 58, y: 230))
        $0.addArc(center: CGPoint(x: 113, y: 194), radius: 55, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
        $0.addCurve(to: CGPoint(x: 113, y: 283), control1: CGPoint(x: 168, y: 230), control2: CGPoint(x: 130, y: 262))
    }
    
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
    
    static let shine = path { $0.addEllipse(in: CGRect(x: 203, y: 264, width: 30, height: 12)) }
    
    static let mouth = path
    {
        $0.move(to: CGPoint(x: 99, y: 341))
        $0.addCurve(to: CGPoint(x: 235, y: 320), control1: CGPoint(x: 136, y: 390), control2: CGPoint(x: 222, y: 384))
        $0.addCurve(to: CGPoint(x: 371, y: 341), control1: CGPoint(x: 248, y: 384), control2: CGPoint(x: 334, y: 390))
    }
    
    static let tongue = path
    {
        $0.move(to: CGPoint(x: 176, y: 374))
        $0.addCurve(to: CGPoint(x: 234, y: 439), control1: CGPoint(x: 176, y: 414), control2: CGPoint(x: 200, y: 439))
        $0.addCurve(to: CGPoint(x: 292, y: 374), control1: CGPoint(x: 268, y: 439), control2: CGPoint(x: 292, y: 414))
        $0.addQuadCurve(to: CGPoint(x: 235, y: 346), control: CGPoint(x: 254, y: 376))
        $0.addQuadCurve(to: CGPoint(x: 176, y: 374), control: CGPoint(x: 216, y: 376))
    }
    
    static let tongueLine = path
    {
        $0.move(to: CGPoint(x: 235, y: 350))
        $0.addLine(to: CGPoint(x: 235, y: 390))
    }
    
    static let whiskers = path
    {
        for center in [CGPoint(x: 114, y: 313), CGPoint(x: 147, y: 310), CGPoint(x: 322, y: 310), CGPoint(x: 356, y: 314)]
        {
            $0.addEllipse(in: CGRect(x: center.x - 8, y: center.y - 8, width: 16, height: 16))
        }
    }
    
    static let closedEye = path
    {
        $0.move(to: CGPoint(x: 0, y: 22))
        $0.addQuadCurve(to: CGPoint(x: 48, y: 22), control: CGPoint(x: 24, y: -14))
    }
    
    private static func path(_ draw: (inout Path) -> Void) -> Path { Path(draw) }
}

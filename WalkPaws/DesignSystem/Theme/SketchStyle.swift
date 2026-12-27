import SwiftUI

/// Rectángulo redondeado con el trazo algo irregular, como dibujado a mano.
/// La misma semilla da siempre el mismo dibujo.
struct SketchShape: Shape
{
    var radius: CGFloat = 18
    var seed: UInt64 = 1
    var wobble: CGFloat = 1.1
    
    func path(in rect: CGRect) -> Path
    {
        var random = SeededRandom(state: seed &* 0x9E3779B97F4A7C15 | 1)
        let area = rect.insetBy(dx: wobble + 1, dy: wobble + 1)
        guard area.width > 0, area.height > 0 else { return Path() }
        
        // Dos puntos casi juntos harían un pico en el trazo.
        var base: [CGPoint] = []
        for point in outline(of: area) where base.last.map({ distance($0, point) > 4 }) ?? true { base.append(point) }
        if base.count > 1, distance(base[0], base[base.count - 1]) <= 4 { base.removeLast() }
        
        let points = base.map
        {
            CGPoint(x: $0.x + random.next(wobble), y: $0.y + random.next(wobble))
        }
        
        return smooth(points)
    }
    
    private func outline(of rect: CGRect) -> [CGPoint]
    {
        let r = min(radius, rect.width / 2, rect.height / 2)
        let corners: [(center: CGPoint, start: Double)] = [
            (CGPoint(x: rect.maxX - r, y: rect.minY + r), -90),
            (CGPoint(x: rect.maxX - r, y: rect.maxY - r), 0),
            (CGPoint(x: rect.minX + r, y: rect.maxY - r), 90),
            (CGPoint(x: rect.minX + r, y: rect.minY + r), 180)
        ]
        var points: [CGPoint] = []
        
        for corner in corners
        {
            let arc = stride(from: 0.0, through: 90, by: 30).map
            {
                angle in
                let radians = (corner.start + angle) * .pi / 180
                return CGPoint(x: corner.center.x + r * cos(radians), y: corner.center.y + r * sin(radians))
            }
            
            if let last = points.last { points += between(last, arc[0]) }
            points += arc
        }
        
        return points + between(points[points.count - 1], points[0])
    }
    
    private func between(_ a: CGPoint, _ b: CGPoint) -> [CGPoint]
    {
        let steps = Int(distance(a, b) / 45)
        guard steps > 0 else { return [] }
        
        return (1...steps).map
        {
            let t = CGFloat($0) / CGFloat(steps + 1)
            return CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
        }
    }
    
    private func smooth(_ points: [CGPoint]) -> Path
    {
        let count = points.count
        var path = Path()
        path.move(to: points[0])
        
        for i in 0..<count
        {
            let a = points[(i + count - 1) % count], b = points[i]
            let c = points[(i + 1) % count], d = points[(i + 2) % count]
            
            path.addCurve(
                to: c,
                control1: control(from: b, along: (a, c), segment: distance(b, c)),
                control2: control(from: c, along: (d, b), segment: distance(b, c))
            )
        }
        
        path.closeSubpath()
        return path
    }
    
    /// Limita la tangente a un tercio del tramo, para que las esquinas no se doblen sobre sí mismas.
    private func control(from point: CGPoint, along line: (CGPoint, CGPoint), segment: CGFloat) -> CGPoint
    {
        let length = max(distance(line.0, line.1), 0.001)
        let reach = segment / 3 / length
        
        return CGPoint(x: point.x + (line.1.x - line.0.x) * reach, y: point.y + (line.1.y - line.0.y) * reach)
    }
    
    private func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat
    {
        hypot(b.x - a.x, b.y - a.y)
    }
}

private struct SeededRandom
{
    var state: UInt64
    
    mutating func next(_ amount: CGFloat) -> CGFloat
    {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        
        return (CGFloat(state % 2001) / 1000 - 1) * amount
    }
}

/// Línea discontinua para separar elementos.
struct DashedLine: Shape
{
    func path(in rect: CGRect) -> Path
    {
        Path
        {
            $0.move(to: CGPoint(x: rect.midX, y: rect.minY))
            $0.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        }
    }
}

extension View
{
    /// Tarjeta dibujada: el relleno va un poco desplazado del contorno, como en una lámina impresa.
    func sketchCard(fill: Color = .white, stroke: Color = Colors.darkGreen, lineWidth: CGFloat = 1.8, radius: CGFloat = 18, seed: UInt64 = 1, offset: CGFloat = 3) -> some View
    {
        background
        {
            ZStack
            {
                SketchShape(radius: radius, seed: seed).fill(fill).offset(x: offset, y: offset)
                SketchShape(radius: radius, seed: seed).stroke(stroke, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
            }
        }
    }
}

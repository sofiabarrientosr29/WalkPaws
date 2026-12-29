import SwiftUI

/// Dibujos de la app. Se mueven con suavidad, salvo si el iPhone tiene activado "Reducir movimiento".
struct DoodleArt: View
{
    enum Drawing: String
    {
        case hero = "art_hero"
        case dogSit = "art_dog_sit"
        case dogWalk = "art_dog_walk"
        case dogSearch = "art_dog_search"
        case leash = "art_leash"
    }
    
    private enum Motion
    {
        case still
        case swing(Double, UnitPoint)
        case drift(CGFloat)
        case pulse(UnitPoint)
        
        var duration: Double
        {
            switch self
            {
            case .still: 1
            case .swing(let degrees, _): degrees > 8 ? 0.35 : 1.4
            case .drift: 3.5
            case .pulse: 0.8
            }
        }
    }
    
    let drawing: Drawing
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    init(_ drawing: Drawing)
    {
        self.drawing = drawing
    }
    
    /// Cada dibujo son varias láminas del mismo tamaño, una encima de otra.
    private var layers: [(name: String, motion: Motion)]
    {
        switch drawing
        {
        case .hero: [
            ("art_hero_sun", .swing(7, UnitPoint(x: 0.134, y: 0.21))),
            ("art_hero_cloud1", .drift(7)),
            ("art_hero_cloud2", .drift(-6)),
            ("art_hero_back", .still),
            ("art_hero_tail", .swing(12, UnitPoint(x: 0.195, y: 0.7))),
            ("art_hero_front", .still),
            ("art_hero_heart", .pulse(UnitPoint(x: 0.48, y: 0.49)))
        ]
        case .dogSit: [
            ("art_dog_sit_tail", .swing(10, UnitPoint(x: 0.75, y: 0.84))),
            ("art_dog_sit_body", .still),
            ("art_dog_sit_heart", .pulse(UnitPoint(x: 0.92, y: 0.17)))
        ]
        case .dogWalk: [
            ("art_dog_walk_tail", .swing(12, UnitPoint(x: 0.2, y: 0.46))),
            ("art_dog_walk_body", .still)
        ]
        case .dogSearch: [("art_dog_search", .swing(3, .bottom))]
        case .leash: [("art_leash", .swing(4, .top))]
        }
    }
    
    var body: some View
    {
        ZStack
        {
            ForEach(layers, id: \.name)
            {
                layer in
                let image = Image(layer.name).resizable().scaledToFit()
                
                if reduceMotion { image }
                else
                {
                    image.phaseAnimator([-1.0, 1.0]) { move($0, layer.motion, phase: $1) }
                        animation: { _ in .easeInOut(duration: layer.motion.duration) }
                }
            }
        }
        // Si la pantalla se recoloca al cargar, el dibujo salta a su sitio; sin esto se desliza al ritmo de su animación.
        .geometryGroup()
        .accessibilityHidden(true)
    }
    
    @ViewBuilder
    private func move(_ view: some View, _ motion: Motion, phase: Double) -> some View
    {
        switch motion
        {
        case .still: view
        case .swing(let degrees, let anchor): view.rotationEffect(.degrees(degrees * phase), anchor: anchor)
        case .drift(let points): view.offset(x: points * phase)
        case .pulse(let anchor): view.scaleEffect(1.04 + 0.1 * phase, anchor: anchor)
        }
    }
}

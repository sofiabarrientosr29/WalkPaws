import SwiftUI

/// El paseo de una publicación: perro y refugio destacados, kilómetros, tiempo y mapa.
struct WalkHighlight: View
{
    let dog: Dog?
    let shelter: Shelter?
    let meters: Int
    let duration: TimeInterval
    let route: [[Double]]
    var onDog: (() -> Void)?
    var onShelter: (() -> Void)?
    
    var body: some View
    {
        VStack(spacing: 14)
        {
            HStack(alignment: .top, spacing: 26)
            {
                if let dog
                {
                    HighlightCircle(name: dog.name, label: .dog, color: Colors.yellow, action: onDog) { DogPhoto(dog: dog) }
                }
                
                if let shelter
                {
                    HighlightCircle(name: shelter.name, label: .shelter, color: Colors.leaf, action: onShelter) { ShelterPhoto(url: shelter.profileImageUrl) }
                }
            }
            .frame(maxWidth: .infinity)
            
            WalkFacts(meters: meters, duration: duration)
            
            if route.count > 1 { RouteMap(route: route.coordinates, shelter: shelter, height: 170) }
        }
    }
}

/// Foto redonda con el nombre destacado encima del borde.
private struct HighlightCircle<Photo: View>: View
{
    let name: String
    let label: LocalizedStringResource
    let color: Color
    let action: (() -> Void)?
    @ViewBuilder let photo: Photo
    
    var body: some View
    {
        Button { action?() } label:
        {
            photo
                .frame(width: 104, height: 104)
                .clipShape(SketchShape(radius: 52, seed: 7))
                .overlay { SketchShape(radius: 52, seed: 7).stroke(Colors.darkGreen, lineWidth: 2.4) }
                .padding(5)
                .background(color, in: SketchShape(radius: 57, seed: 11))
                .overlay(alignment: .bottom)
                {
                    Text(name)
                        .font(Fonts.hand(16))
                        .foregroundStyle(Colors.darkGreen)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .padding(.horizontal, 14)
                        .frame(height: 32)
                        .frame(maxWidth: 136)
                        .fixedSize()
                        .sketchCard(fill: color, radius: 16, seed: UInt64(name.count), offset: 0)
                        .offset(y: 16)
                }
                .padding(.bottom, 16)
                .frame(minWidth: 130)
        }
        .buttonStyle(.plain)
        .allowsHitTesting(action != nil)
        .accessibilityElement()
        .accessibilityLabel("\(label): \(name)")
        .accessibilityAddTraits(action == nil ? [] : .isButton)
    }
}

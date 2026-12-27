import CoreLocation
import SwiftUI

struct ShelterPin: View
{
    var body: some View
    {
        Image("ico_home")
            .resizable()
            .scaledToFit()
            .padding(7)
            .frame(width: 42, height: 42)
            .background(Colors.darkGreen, in: .circle)
            .overlay { Circle().stroke(Colors.beis, lineWidth: 2.5) }
    }
}

/// Tu posición durante el paseo: el perro que te acompaña.
struct DogMarker: View
{
    let dog: Dog
    
    var body: some View
    {
        Image("dog_\(dog.coat.rawValue)_1")
            .resizable()
            .scaledToFit()
            .padding(7)
            .frame(width: 60, height: 60)
            .background(Colors.beis, in: .circle)
            .overlay { Circle().stroke(Colors.orange, lineWidth: 3.5) }
            .accessibilityLabel("Tú y \(dog.name)")
    }
}

extension Shelter
{
    var coordinate: CLLocationCoordinate2D?
    {
        guard let latitude, let longitude else { return nil }
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

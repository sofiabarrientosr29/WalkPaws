import MapKit
import SwiftUI

struct ShelterFinderMap: View
{
    @ObservedObject var state: ShelterFinderState
    let shelters: [Shelter]
    let onSelect: (Shelter) -> Void
    
    var body: some View
    {
        // El límite evita que, con un solo refugio, el mapa se acerque tanto que no se reconozca nada.
        Map(position: $state.camera, bounds: MapCameraBounds(minimumDistance: 6_000))
        {
            ForEach(shelters)
            {
                shelter in
                if let coordinate = shelter.coordinate
                {
                    Annotation(shelter.name, coordinate: coordinate)
                    {
                        Button { onSelect(shelter) } label: { ShelterPin() }
                            .buttonStyle(.plain)
                            .accessibilityLabel(shelter.name)
                    }
                }
            }
            
            UserAnnotation()
        }
        .mapStyle(.standard(pointsOfInterest: .excludingAll))
        .frame(height: 230)
        .clipShape(SketchShape(radius: 22, seed: 14))
        .overlay { SketchShape(radius: 22, seed: 14).stroke(Colors.darkGreen, lineWidth: 2) }
    }
}

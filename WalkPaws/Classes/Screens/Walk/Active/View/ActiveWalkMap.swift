import MapKit
import SwiftUI

struct ActiveWalkMap: View
{
    @ObservedObject var state: ActiveWalkState
    
    var body: some View
    {
        Map(position: $state.camera)
        {
            if let coordinate = state.walk.shelter.coordinate
            {
                // Zona en la que se puede terminar.
                MapCircle(center: coordinate, radius: Constants.walkRadius)
                    .foregroundStyle(Colors.yellow.opacity(0.25))
                    .stroke(Colors.orange, style: StrokeStyle(lineWidth: 2, dash: [6, 6]))
                
                Annotation(state.walk.shelter.name, coordinate: coordinate) { ShelterPin() }
            }
            
            if state.manager.route.count > 1
            {
                MapPolyline(coordinates: state.manager.route)
                    .stroke(Colors.orange, style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round))
            }
            
            UserAnnotation { DogMarker(dog: state.walk.dog) }
        }
        .mapStyle(.standard(pointsOfInterest: .excludingAll))
        .mapControlVisibility(.hidden)
    }
}

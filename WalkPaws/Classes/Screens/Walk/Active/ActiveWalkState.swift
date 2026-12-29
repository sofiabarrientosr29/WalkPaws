import Combine
import MapKit
import SwiftUI

@MainActor
class ActiveWalkState: ObservableObject
{
    @Published var walk = ActiveWalk()
    @Published var camera = MapCameraPosition.userLocation(fallback: .automatic)
    
    let manager = WalkManager.shared
}

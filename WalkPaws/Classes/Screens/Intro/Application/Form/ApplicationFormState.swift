import Combine
import MapKit
import SwiftUI

class ApplicationFormState: ObservableObject
{
    /// La solicitud anterior, si se rechazó.
    @Published var previous: ShelterApplication?
    
    @Published var name = ""
    @Published var cif = ""
    @Published var address = ""
    @Published var city = ""
    @Published var phone = ""
    @Published var description = ""
    @Published var document: PickedDocument?
    @Published var coordinate: CLLocationCoordinate2D?
    @Published var camera = MapCameraPosition.automatic
    @Published var isLocating = false
    @Published var isSending = false
}

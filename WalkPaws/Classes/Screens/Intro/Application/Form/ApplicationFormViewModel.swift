import Combine
import MapKit
import SwiftUI

class ApplicationFormViewModel: BaseViewModel
{
    @Published var state = ApplicationFormState()
    
    let request = ShelterAccountRequest()
    private let onSent: () async -> Void
    
    
    // MARK: - Init
    init(previous: ShelterApplication?, onSent: @escaping () async -> Void)
    {
        self.onSent = onSent
        super.init()
        
        state.previous = previous
        state.name = previous?.name ?? ""
        state.cif = previous?.cif ?? ""
        state.address = previous?.address ?? ""
        state.city = previous?.city ?? ""
        state.phone = previous?.phone ?? ""
        state.description = previous?.description ?? ""
    }
    
    
    // MARK: - Methods
    func locate()
    {
        guard !state.address.trimmed.isEmpty, !state.city.trimmed.isEmpty else
        {
            showAlert(title: .missingInformation, text: .enterAddress)
            return
        }
        
        state.isLocating = true
        
        Task
        {
            defer { state.isLocating = false }
            
            guard let item = try? await MKGeocodingRequest(addressString: "\(state.address.trimmed), \(state.city.trimmed)")?.mapItems.first else
            {
                showAlert(title: .addressNotFound, text: .checkStreetAndCity)
                return
            }
            
            let center = item.location.coordinate
            state.camera = .region(MKCoordinateRegion(center: center, latitudinalMeters: 500, longitudinalMeters: 500))
            state.coordinate = center
        }
    }
    
    func send()
    {
        let cif = state.cif.uppercased().filter { $0.isLetter || $0.isNumber }
        
        guard state.name.trimmed.count >= 2, state.address.trimmed.count >= 5, state.city.trimmed.count >= 2, state.phone.filter(\.isNumber).count >= 6 else
        {
            showAlert(title: .missingInformation, text: .fillAllFields)
            return
        }
        
        guard TaxIdValidator.isValid(cif) else
        {
            showAlert(title: .invalidTaxId, text: .checkTaxId)
            return
        }
        
        guard let coordinate = state.coordinate else
        {
            showAlert(title: .locationMissing, text: .findOnMapFirst)
            return
        }
        
        guard let document = state.document else
        {
            showAlert(title: .documentMissing, text: .attachShelterDocument)
            return
        }
        
        state.isSending = true
        
        Task
        {
            defer { state.isSending = false }
            
            do
            {
                var application = ShelterApplication()
                application.name = String(state.name.trimmed.prefix(80))
                application.cif = cif
                application.address = String(state.address.trimmed.prefix(160))
                application.city = String(state.city.trimmed.prefix(60))
                application.latitude = coordinate.latitude
                application.longitude = coordinate.longitude
                application.phone = String(state.phone.trimmed.prefix(20))
                application.description = state.description.trimmed
                
                try await request.sendApplication(application, document: document)
                
                await onSent()
            }
            catch
            {
                showError(error, title: .couldntSend)
            }
        }
    }
}

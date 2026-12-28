import MapKit
import SwiftUI

struct ShelterApplicationForm: View
{
    let previous: ShelterApplication?
    let onSent: () async -> Void
    
    @State private var name: String
    @State private var cif: String
    @State private var address: String
    @State private var city: String
    @State private var phone: String
    @State private var description: String
    @State private var document: PickedDocument?
    @State private var coordinate: CLLocationCoordinate2D?
    @State private var camera = MapCameraPosition.automatic
    @State private var isLocating = false
    @State private var isSending = false
    @State private var alert: AppAlert?
    
    init(previous: ShelterApplication?, onSent: @escaping () async -> Void)
    {
        self.previous = previous
        self.onSent = onSent
        _name = State(initialValue: previous?.name ?? "")
        _cif = State(initialValue: previous?.cif ?? "")
        _address = State(initialValue: previous?.address ?? "")
        _city = State(initialValue: previous?.city ?? "")
        _phone = State(initialValue: previous?.phone ?? "+34")
        _description = State(initialValue: previous?.description ?? "")
    }
    
    var body: some View
    {
        VStack(alignment: .leading, spacing: 18)
        {
            VStack(spacing: 6)
            {
                DoodleArt(.hero).clipShape(SketchShape(radius: 24, seed: 14))
                Text("Datos del refugio").font(Fonts.hand(30)).foregroundStyle(Colors.darkGreen).accessibilityAddTraits(.isHeader)
                Text("Paso 2 de 2. Los revisamos antes de activar la cuenta.").font(Fonts.Manrope.medium(16)).foregroundStyle(Colors.green)
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            
            if previous?.status == .rejected
            {
                VStack(alignment: .leading, spacing: 4)
                {
                    Text("No hemos podido aprobarla").font(Fonts.hand(18)).foregroundStyle(Colors.darkGreen)
                    Text(previous?.note ?? tr("Revisa los datos y vuelve a enviarla.")).font(Fonts.Manrope.medium(15)).foregroundStyle(Colors.green)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .sketchCard(fill: Colors.softOrange, seed: 33)
            }
            
            FormField(title: tr("Nombre del refugio")) { AppTextField(placeholder: tr("Nombre del refugio"), icon: "icn_paw_darkGreen", text: $name) }
            
            FormField(title: tr("CIF"))
            {
                AppTextField(placeholder: "G12345678", icon: "icn_user", text: $cif)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
            }
            
            FormField(title: tr("Teléfono")) { AppTextField(placeholder: tr("Número de teléfono"), icon: "icn_phone", kind: .phone, text: $phone) }
            FormField(title: tr("Dirección")) { AppTextField(placeholder: tr("Calle y número"), icon: "icn_location", text: $address) }
            FormField(title: tr("Ciudad")) { AppTextField(placeholder: tr("Ciudad"), icon: "icn_location", text: $city) }
            
            location
            
            FormField(title: tr("Sobre el refugio")) { SketchTextArea(placeholder: tr("Vuestra historia, horarios, qué necesitáis..."), text: $description, limit: 600, lines: 3...8) }
            
            FormField(title: tr("Documento que acredite el refugio"))
            {
                DocumentButton(document: $document)
                Text("Estatutos, inscripción en el registro o licencia. Solo lo vemos nosotros para revisarla.").font(Fonts.Manrope.regular(13)).foregroundStyle(Colors.gray)
            }
            
            PrimaryButton(title: tr("Enviar solicitud"), isLoading: isSending, action: send)
        }
        .disabled(isSending)
        .onChange(of: [address, city]) { coordinate = nil }
        .appAlert($alert)
    }
    
    // MARK: - Location
    @ViewBuilder
    private var location: some View
    {
        if coordinate == nil
        {
            Button(action: locate)
            {
                HStack(spacing: 8)
                {
                    if isLocating { ProgressView().tint(Colors.darkGreen) }
                    else { Image(systemName: "mappin.and.ellipse") }
                    Text("Buscar en el mapa")
                }
                .font(Fonts.Manrope.bold(15))
                .foregroundStyle(Colors.darkGreen)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .sketchCard(fill: Colors.softYellow, seed: 18)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .disabled(isLocating)
        }
        else
        {
            FormField(title: tr("Mueve el mapa hasta dejar la huella sobre el refugio"))
            {
                Map(position: $camera, interactionModes: [.pan, .zoom])
                    .onMapCameraChange { coordinate = $0.region.center }
                    .frame(height: 220)
                    .overlay { ShelterPin().allowsHitTesting(false) }
                    .clipShape(SketchShape(radius: 20, seed: 16))
                    .overlay { SketchShape(radius: 20, seed: 16).stroke(Colors.darkGreen, lineWidth: 2) }
                
                Text("Es importante: los paseos empiezan y terminan a menos de 200 m de este punto.").font(Fonts.Manrope.regular(13)).foregroundStyle(Colors.gray)
            }
        }
    }
    
    private func locate()
    {
        guard !address.trimmed.isEmpty, !city.trimmed.isEmpty else
        {
            alert = AppAlert(title: tr("Campos incompletos"), message: tr("Escribe la dirección y la ciudad."))
            return
        }
        
        isLocating = true
        
        Task
        {
            defer { isLocating = false }
            
            guard let item = try? await MKGeocodingRequest(addressString: "\(address.trimmed), \(city.trimmed)")?.mapItems.first else
            {
                alert = AppAlert(title: tr("No encontramos esa dirección"), message: tr("Revisa la calle y la ciudad."))
                return
            }
            
            let center = item.location.coordinate
            camera = .region(MKCoordinateRegion(center: center, latitudinalMeters: 500, longitudinalMeters: 500))
            coordinate = center
        }
    }
    
    // MARK: - Send
    private func send()
    {
        let cif = cif.uppercased().filter { $0.isLetter || $0.isNumber }
        
        guard name.trimmed.count >= 2, address.trimmed.count >= 5, city.trimmed.count >= 2, phone.filter(\.isNumber).count >= 6 else
        {
            alert = AppAlert(title: tr("Campos incompletos"), message: tr("Por favor, rellena todos los campos."))
            return
        }
        
        guard TaxIdValidator.isValid(cif) else
        {
            alert = AppAlert(title: tr("CIF no válido"), message: tr("Revisa la letra y los números. Si no tienes CIF, tu cuenta es la de usuario."))
            return
        }
        
        guard let coordinate else
        {
            alert = AppAlert(title: tr("Falta la ubicación"), message: tr("Toca \"Buscar en el mapa\" y coloca el refugio."))
            return
        }
        
        guard let document else
        {
            alert = AppAlert(title: tr("Falta el documento"), message: tr("Adjunta una foto o un PDF que acredite el refugio."))
            return
        }
        
        isSending = true
        
        Task
        {
            defer { isSending = false }
            
            do
            {
                try await ShelterAccountRequest.shared.sendApplication(
                    name: String(name.trimmed.prefix(80)),
                    cif: cif,
                    address: String(address.trimmed.prefix(160)),
                    city: String(city.trimmed.prefix(60)),
                    latitude: coordinate.latitude,
                    longitude: coordinate.longitude,
                    phone: String(phone.trimmed.prefix(20)),
                    description: description.trimmed,
                    document: document
                )
                
                await onSent()
            }
            catch
            {
                print("ERROR SEND APPLICATION:", error)
                alert = AppAlert(title: tr("No se pudo enviar"), message: ShelterAccountRequest.message(for: error))
            }
        }
    }
}

import MapKit
import SwiftUI

/// Datos del refugio que se envían para revisar.
struct ApplicationFormScreen: View
{
    @StateObject var viewModel: ApplicationFormViewModel
    
    
    // MARK: - Init
    init(previous: ShelterApplication?, onSent: @escaping () async -> Void)
    {
        _viewModel = StateObject(wrappedValue: ApplicationFormViewModel(previous: previous, onSent: onSent))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            ApplicationFormView(
                state: viewModel.state,
                onLocate: viewModel.locate,
                onSend: viewModel.send
            )
        }
    }
}


struct ApplicationFormView: View
{
    @ObservedObject var state: ApplicationFormState
    var onLocate: () -> Void = {}
    var onSend: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        VStack(alignment: .leading, spacing: 18)
        {
            VStack(spacing: 6)
            {
                DoodleArt(.hero).clipShape(SketchShape(radius: 24, seed: 14))
                Text(.shelterDetails).style(Styles.title2).accessibilityAddTraits(.isHeader)
                Text(.shelterStepTwo).style(Styles.text1)
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            
            if state.previous?.status == .rejected
            {
                VStack(alignment: .leading, spacing: 4)
                {
                    Text(.weCouldntApproveIt).style(Styles.cellTitle)
                    Text(state.previous?.note ?? tr(.checkAndResend)).style(Styles.text2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .sketchCard(fill: Colors.softOrange, seed: 33)
            }
            
            FormField(title: .shelterName) { AppTextField(placeholder: .shelterName, icon: "icn_paw_darkGreen", text: $state.name) }
            
            FormField(title: .taxIdCif)
            {
                AppTextField(placeholder: "G12345678", icon: "icn_user", text: $state.cif)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
            }
            
            FormField(title: .phone) { PhoneField(phone: $state.phone) }
            FormField(title: .address) { AppTextField(placeholder: .streetAndNumber, icon: "icn_location", text: $state.address) }
            FormField(title: .city) { AppTextField(placeholder: .city, icon: "icn_location", text: $state.city) }
            
            location
            
            FormField(title: .aboutTheShelter) { SketchTextArea(placeholder: .shelterStoryExample, text: $state.description, limit: 600, lines: 3...8) }
            
            FormField(title: .documentProvingTheShelter)
            {
                DocumentButton(document: $state.document)
                Text(.documentHelp).style(Styles.note)
            }
            
            PrimaryButton(title: .sendRequest, isLoading: state.isSending, action: onSend)
        }
        .disabled(state.isSending)
        .onChange(of: [state.address, state.city]) { state.coordinate = nil }
    }
    
    // MARK: - Location
    @ViewBuilder
    private var location: some View
    {
        if state.coordinate == nil
        {
            Button(action: onLocate)
            {
                HStack(spacing: 8)
                {
                    if state.isLocating { ProgressView().tint(Colors.darkGreen) }
                    else { Image(systemName: "mappin.and.ellipse") }
                    Text(.findOnTheMap)
                }
                .style(Styles.button)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .sketchCard(fill: Colors.softYellow, seed: 18)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .disabled(state.isLocating)
        }
        else
        {
            FormField(title: .moveMapToShelter)
            {
                Map(position: $state.camera, interactionModes: [.pan, .zoom])
                    .onMapCameraChange { state.coordinate = $0.region.center }
                    .frame(height: 220)
                    .overlay { ShelterPin().allowsHitTesting(false) }
                    .clipShape(SketchShape(radius: 20, seed: 16))
                    .overlay { SketchShape(radius: 20, seed: 16).stroke(Colors.darkGreen, lineWidth: 2) }
                
                Text(.shelterLocationInfo).style(Styles.note)
            }
        }
    }
}


// MARK: - Preview
#Preview { ScrollView { ApplicationFormView(state: ApplicationFormState()) } }

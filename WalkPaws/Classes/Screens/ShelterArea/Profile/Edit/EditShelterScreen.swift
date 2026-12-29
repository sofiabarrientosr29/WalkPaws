import SwiftUI

/// Fotos, descripción y teléfono. El nombre y la dirección se revisaron y no se cambian desde la app.
struct EditShelterScreen: View
{
    @StateObject var viewModel: EditShelterViewModel
    
    
    // MARK: - Init
    init(shelter: Shelter)
    {
        _viewModel = StateObject(wrappedValue: EditShelterViewModel(shelter: shelter))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            EditShelterView(
                state: viewModel.state,
                onPhotoError: viewModel.showPhotoError,
                onSave: viewModel.save
            )
        }
    }
}


struct EditShelterView: View
{
    @ObservedObject var state: EditShelterState
    var onPhotoError: () -> Void = {}
    var onSave: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 20)
            {
                Text(.editInformation).style(Styles.title3).accessibilityAddTraits(.isHeader)
                
                FormField(title: .coverPhoto) { ShelterPhotoField(url: state.shelter.bannerImageUrl, height: 160, data: $state.cover, onError: onPhotoError) }
                FormField(title: .profilePhoto) { ShelterPhotoField(url: state.shelter.profileImageUrl, height: 120, data: $state.photo, onError: onPhotoError).frame(width: 120) }
                FormField(title: .phone) { PhoneField(phone: $state.phone) }
                FormField(title: .aboutTheShelter) { SketchTextArea(placeholder: .shelterStoryExample, text: $state.description, limit: 600, lines: 4...10) }
                
                Text(.contactToChangeName)
                    .style(Styles.note)
                
                PrimaryButton(title: .save, isLoading: state.isSaving, action: onSave)
            }
            .disabled(state.isSaving)
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .scrollDismissesKeyboard(.interactively)
        .detailScreen(canSwipeBack: !state.isSaving)
    }
}


// MARK: - Preview
#Preview { EditShelterView(state: EditShelterState()) }

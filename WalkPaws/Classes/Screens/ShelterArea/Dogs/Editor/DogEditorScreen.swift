import PhotosUI
import SwiftUI

/// Añadir un perro o cambiar sus datos.
struct DogEditorScreen: View
{
    @StateObject var viewModel: DogEditorViewModel
    
    
    // MARK: - Init
    init(dog: Dog?)
    {
        _viewModel = StateObject(wrappedValue: DogEditorViewModel(dog: dog))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            DogEditorView(
                state: viewModel.state,
                onBack: viewModel.close,
                onPhotos: viewModel.loadPhotos,
                onSave: viewModel.save
            )
        }
    }
}


struct DogEditorView: View
{
    @ObservedObject var state: DogEditorState
    var onBack: () -> Void = {}
    var onPhotos: () async -> Void = {}
    var onSave: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 22)
            {
                Text(state.dog == nil ? .newDog : .editDog)
                    .style(Styles.title3)
                    .accessibilityAddTraits(.isHeader)
                
                DogPhotosField(state: state)
                DogBasicFields(state: state)
                DogCharacterFields(state: state)
                DogStatusFields(state: state)
                DogOperationFields(state: state)
                
                PrimaryButton(title: state.dog == nil ? .addDog : .save, isLoading: state.isSaving, action: onSave)
                    .disabled(state.isLoadingPhotos)
            }
            .disabled(state.isSaving)
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .scrollDismissesKeyboard(.interactively)
        .detailScreen(canSwipeBack: !state.isSaving && !state.hasChanges, onBack: onBack)
        .onChange(of: state.draft.unmapping()) { state.hasChanges = true }
        .onChange(of: state.draft.photos.map(\.id)) { state.hasChanges = true }
        .task(id: state.pickerItems) { await onPhotos() }
    }
}


// MARK: - Preview
#Preview { DogEditorView(state: DogEditorState()) }

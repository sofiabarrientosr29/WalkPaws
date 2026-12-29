import PhotosUI
import SwiftUI

/// Cambiar la foto, el nombre, los apellidos y el teléfono.
struct EditProfileScreen: View
{
    @StateObject var viewModel: EditProfileViewModel
    
    
    // MARK: - Init
    init(profile: Profile, avatar: UIImage?, onSave: @escaping () async -> Void)
    {
        _viewModel = StateObject(wrappedValue: EditProfileViewModel(profile: profile, avatar: avatar, onSave: onSave))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            EditProfileView(
                state: viewModel.state,
                onPhoto: viewModel.loadPhoto,
                onRemovePhoto: viewModel.removePhoto,
                onSave: viewModel.save
            )
        }
    }
}


struct EditProfileView: View
{
    @ObservedObject var state: EditProfileState
    var onPhoto: () async -> Void = {}
    var onRemovePhoto: () -> Void = {}
    var onSave: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            VStack(spacing: 20)
            {
                Text(.editProfile)
                    .style(Styles.title3)
                    .accessibilityAddTraits(.isHeader)
                
                photo
                
                VStack(spacing: 14)
                {
                    field(.firstName) { AppTextField(placeholder: .firstName, icon: "icn_user", text: $state.firstName) }
                    field(.lastName) { AppTextField(placeholder: .lastName, icon: "icn_user", text: $state.lastName) }
                    field(.phone) { PhoneField(phone: $state.phone) }
                    field(.city) { AppTextField(placeholder: .whereDoYouLive, icon: "icn_location", text: $state.city) }
                    field(.aboutYou) { SketchTextArea(placeholder: .aboutYouOptional, text: $state.bio, limit: 200, lines: 3...6) }
                    
                    Text(.publicProfileInfo)
                        .style(Styles.note)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                
                PrimaryButton(title: .save, isLoading: state.isSaving, action: onSave)
                    .disabled(state.isLoadingPhoto)
            }
            .padding(24)
        }
        .scrollDismissesKeyboard(.interactively)
        .detailScreen(canSwipeBack: !state.isSaving)
        .task(id: state.pickerItem) { await onPhoto() }
    }
    
    private var photo: some View
    {
        VStack(spacing: 12)
        {
            ProfileAvatar(image: state.avatar, name: state.firstName, size: 130)
                .overlay { if state.isLoadingPhoto { ProgressView().tint(Colors.darkGreen) } }
            
            PhotosPicker(selection: $state.pickerItem, matching: .images)
            {
                Label(state.hasPhoto ? .changePhoto : .addPhoto, systemImage: "camera.fill")
                    .style(Styles.button)
                    .padding(.horizontal, 18)
                    .frame(height: 44)
                    .sketchCard(fill: Colors.leaf, radius: 22, seed: 9)
                    .contentShape(.capsule)
            }
            .buttonStyle(.plain)
            
            if state.hasPhoto
            {
                Button(.removePhoto, action: onRemovePhoto)
                .font(Fonts.Manrope.bold(14))
                .foregroundStyle(Colors.gray)
                .underline()
            }
        }
        .disabled(state.isSaving)
    }
    
    private func field(_ title: LocalizedStringResource, @ViewBuilder content: () -> some View) -> some View
    {
        VStack(alignment: .leading, spacing: 6)
        {
            Text(title)
                .style(Styles.fieldLabel)
                .accessibilityHidden(true)
            
            content()
        }
        .disabled(state.isSaving)
    }
}


// MARK: - Preview
#Preview { EditProfileView(state: EditProfileState()) }

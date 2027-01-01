import PhotosUI
import SwiftUI

/// Cambiar la portada, la foto, el nombre, los apellidos y el teléfono.
struct EditProfileScreen: View
{
  @StateObject var viewModel: EditProfileViewModel
  
  
  // MARK: - Init
  init(profile: Profile, avatar: UIImage?, coverURL: URL?, onSave: @escaping () async -> Void)
  {
    _viewModel = StateObject(wrappedValue: EditProfileViewModel(profile: profile, avatar: avatar, coverURL: coverURL, onSave: onSave))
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
        onPhotoError: viewModel.showPhotoError,
        onRemoveCover: viewModel.removeCover,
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
  var onPhotoError: () -> Void = {}
  var onRemoveCover: () -> Void = {}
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
        
        cover
        photo
        
        VStack(spacing: 14)
        {
          field(.firstName) { AppTextField(placeholder: .firstName, icon: .icnUser, text: $state.firstName) }
          field(.lastName) { AppTextField(placeholder: .lastName, icon: .icnUser, text: $state.lastName) }
          field(.phone) { PhoneField(phone: $state.phone) }
          field(.city) { AppTextField(placeholder: .whereDoYouLive, icon: .icnLocation, text: $state.city) }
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
  
  private var cover: some View
  {
    VStack(spacing: 10)
    {
      field(.coverPhoto)
      {
        CoverPhotoField(
          url: state.removesCover ? nil : state.coverURL?.absoluteString,
          placeholder: .imgUserPlaceholder,
          height: 130,
          data: $state.cover,
          onError: onPhotoError
        )
      }
      
      if state.hasCover
      {
        Button(.useDefaultCover, action: onRemoveCover)
          .style(Styles.link.size(14))
          .underline()
      }
    }
  }
  
  private var photo: some View
  {
    VStack(spacing: 12)
    {
      ProfileAvatar(image: state.avatar, name: state.firstName, size: 130)
        .overlay { if state.isLoadingPhoto { ProgressView().tint(Colors.darkGreen) } }
      
      PhotosPicker(selection: $state.pickerItem, matching: .images)
      {
        Label(state.hasPhoto ? .changePhoto : .addPhoto, image: .icnCamera)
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
        .style(Styles.link.size(14))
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

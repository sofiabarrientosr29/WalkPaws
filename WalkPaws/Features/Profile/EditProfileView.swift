import PhotosUI
import SwiftUI

/// Cambiar la foto, el nombre, los apellidos y el teléfono.
struct EditProfileView: View
{
    let profile: Profile
    let onSave: () async -> Void
    
    @State private var firstName: String
    @State private var lastName: String
    @State private var phone: String
    @State private var avatar: UIImage?
    @State private var change: ProfileRequest.AvatarChange = .none
    @State private var pickerItem: PhotosPickerItem?
    @State private var isLoadingPhoto = false
    @State private var isSaving = false
    @State private var alert: AppAlert?
    
    @Environment(\.dismiss) private var dismiss
    
    init(profile: Profile, avatar: UIImage?, onSave: @escaping () async -> Void)
    {
        self.profile = profile
        self.onSave = onSave
        _firstName = State(initialValue: profile.first_name)
        _lastName = State(initialValue: profile.last_name)
        _phone = State(initialValue: profile.phone ?? "")
        _avatar = State(initialValue: avatar)
    }
    
    private var hasPhoto: Bool
    {
        switch change
        {
        case .none: profile.avatar_path != nil
        case .new: true
        case .remove: false
        }
    }
    
    var body: some View
    {
        ScrollView
        {
            VStack(spacing: 20)
            {
                Text("Editar perfil")
                    .font(Fonts.hand(28))
                    .foregroundStyle(Colors.darkGreen)
                    .accessibilityAddTraits(.isHeader)
                
                photo
                
                VStack(spacing: 14)
                {
                    field("Nombre") { AppTextField(placeholder: "Nombre", icon: "icn_user", text: $firstName) }
                    field("Apellidos") { AppTextField(placeholder: "Apellidos", icon: "icn_user", text: $lastName) }
                    field("Teléfono") { AppTextField(placeholder: "Número de teléfono", icon: "icn_phone", kind: .phone, text: $phone) }
                }
                
                PrimaryButton(title: "Guardar", isLoading: isSaving, action: save)
                    .disabled(isLoadingPhoto)
            }
            .padding(24)
            .padding(.top, 10)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Colors.beis)
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled(isSaving)
        .appAlert($alert)
        .task(id: pickerItem) { await loadPhoto() }
    }
    
    private var photo: some View
    {
        VStack(spacing: 12)
        {
            ProfileAvatar(image: avatar, name: firstName, size: 130)
                .overlay { if isLoadingPhoto { ProgressView().tint(Colors.darkGreen) } }
            
            PhotosPicker(selection: $pickerItem, matching: .images)
            {
                Label(hasPhoto ? "Cambiar foto" : "Añadir foto", systemImage: "camera.fill")
                    .font(Fonts.Manrope.bold(15))
                    .foregroundStyle(Colors.darkGreen)
                    .padding(.horizontal, 18)
                    .frame(height: 44)
                    .sketchCard(fill: Colors.leaf, radius: 22, seed: 9)
                    .contentShape(.capsule)
            }
            .buttonStyle(.plain)
            
            if hasPhoto
            {
                Button("Quitar foto")
                {
                    pickerItem = nil
                    avatar = nil
                    change = profile.avatar_path == nil ? .none : .remove
                }
                .font(Fonts.Manrope.bold(14))
                .foregroundStyle(Colors.gray)
                .underline()
            }
        }
        .disabled(isSaving)
    }
    
    private func field(_ title: String, @ViewBuilder content: () -> some View) -> some View
    {
        VStack(alignment: .leading, spacing: 6)
        {
            Text(title)
                .font(Fonts.Manrope.bold(14))
                .foregroundStyle(Colors.green)
                .accessibilityHidden(true)
            
            content()
        }
        .disabled(isSaving)
    }
    
    // MARK: - Actions
    private func loadPhoto() async
    {
        guard let pickerItem else { return }
        
        isLoadingPhoto = true
        defer { isLoadingPhoto = false }
        
        let data = try? await pickerItem.loadTransferable(type: Data.self)
        guard !Task.isCancelled else { return }
        
        guard let data, let jpeg = ImageResizer.jpeg(from: data) else
        {
            alert = AppAlert(title: "Foto no disponible", message: "No se pudo abrir esa foto. Prueba con otra.")
            return
        }
        
        avatar = UIImage(data: jpeg)
        change = .new(jpeg)
    }
    
    private func save()
    {
        guard !firstName.trimmed.isEmpty, !lastName.trimmed.isEmpty else
        {
            alert = AppAlert(title: "Campos incompletos", message: "Escribe tu nombre y tus apellidos.")
            return
        }
        
        isSaving = true
        
        Task
        {
            defer { isSaving = false }
            
            do
            {
                let phone = phone.trimmed
                
                try await ProfileRequest.shared.updateMyProfile(
                    profile,
                    firstName: firstName.trimmed,
                    lastName: lastName.trimmed,
                    phone: phone.isEmpty || phone == "+" ? nil : phone,
                    avatar: change
                )
                
                await onSave()
                dismiss()
            }
            catch
            {
                print("ERROR UPDATE PROFILE:", error)
                alert = AppAlert(title: "Error", message: "No se pudieron guardar los cambios. Inténtalo de nuevo.")
            }
        }
    }
}

import PhotosUI
import SwiftUI

/// Fotos, descripción y teléfono. El nombre y la dirección se revisaron y no se cambian desde la app.
struct EditShelterView: View
{
    let shelter: Shelter
    
    @Environment(ShelterStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    
    @State private var description: String
    @State private var phone: String
    @State private var photo: Data?
    @State private var cover: Data?
    @State private var isSaving = false
    @State private var alert: AppAlert?
    
    init(shelter: Shelter)
    {
        self.shelter = shelter
        _description = State(initialValue: shelter.description ?? "")
        _phone = State(initialValue: shelter.phone ?? "")
    }
    
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 20)
            {
                Text("Editar información").font(Fonts.hand(28)).foregroundStyle(Colors.darkGreen).accessibilityAddTraits(.isHeader)
                
                FormField(title: tr("Foto de portada")) { ShelterPhotoField(url: shelter.banner_image_url, height: 160, data: $cover, onError: showPhotoError) }
                FormField(title: tr("Foto de perfil")) { ShelterPhotoField(url: shelter.profile_image_url, height: 120, data: $photo, onError: showPhotoError).frame(width: 120) }
                FormField(title: tr("Teléfono")) { AppTextField(placeholder: tr("Número de teléfono"), icon: "icn_phone", kind: .phone, text: $phone) }
                FormField(title: tr("Sobre el refugio")) { SketchTextArea(placeholder: tr("Vuestra historia, horarios, qué necesitáis..."), text: $description, limit: 600, lines: 4...10) }
                
                Text("Para cambiar el nombre o la dirección, escríbenos: los comprobamos antes.")
                    .font(Fonts.Manrope.regular(13))
                    .foregroundStyle(Colors.gray)
                
                PrimaryButton(title: tr("Guardar"), isLoading: isSaving, action: save)
            }
            .disabled(isSaving)
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .scrollDismissesKeyboard(.interactively)
        .detailScreen(canSwipeBack: !isSaving)
        .appAlert($alert)
    }
    
    private func showPhotoError()
    {
        alert = AppAlert(title: tr("Foto no disponible"), message: tr("No se pudo abrir esa foto. Prueba con otra."))
    }
    
    private func save()
    {
        isSaving = true
        
        Task
        {
            defer { isSaving = false }
            
            do
            {
                try await ShelterAccountRequest.shared.updateShelter(shelter, description: description.trimmed, phone: phone.trimmed == "+" ? "" : phone.trimmed, photo: photo, cover: cover)
                await store.load()
                dismiss()
            }
            catch
            {
                print("ERROR UPDATE SHELTER:", error)
                alert = AppAlert(title: tr("No se pudo guardar"), message: ShelterAccountRequest.message(for: error))
            }
        }
    }
}

private struct ShelterPhotoField: View
{
    let url: String?
    let height: CGFloat
    @Binding var data: Data?
    let onError: () -> Void
    
    @State private var item: PhotosPickerItem?
    @State private var isLoading = false
    
    var body: some View
    {
        PhotosPicker(selection: $item, matching: .images)
        {
            Color.clear
                .frame(height: height)
                .overlay
                {
                    if let data, let image = UIImage(data: data) { Image(uiImage: image).resizable().scaledToFill() }
                    else { ShelterPhoto(url: url) }
                }
                .clipShape(SketchShape(radius: 20, seed: 11))
                .overlay { SketchShape(radius: 20, seed: 11).stroke(Colors.darkGreen, lineWidth: 1.8) }
                .overlay(alignment: .bottomTrailing)
                {
                    Group
                    {
                        if isLoading { ProgressView().tint(Colors.darkGreen) }
                        else { Image(systemName: "camera.fill").font(.system(size: 15, weight: .bold)).foregroundStyle(Colors.darkGreen) }
                    }
                    .frame(width: 38, height: 38)
                    .background(Colors.yellow, in: .circle)
                    .padding(8)
                }
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Cambiar foto")
        .task(id: item)
        {
            guard let item else { return }
            isLoading = true
            defer { isLoading = false }
            
            let raw = try? await item.loadTransferable(type: Data.self)
            guard !Task.isCancelled else { return }
            
            if let raw, let jpeg = ImageResizer.jpeg(from: raw, maxSize: 1600) { data = jpeg }
            else { onError() }
        }
    }
}

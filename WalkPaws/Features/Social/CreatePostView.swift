import PhotosUI
import SwiftUI

struct CreatePostView: View
{
    private struct Photo: Identifiable
    {
        let id = UUID()
        let data: Data
        let image: UIImage
    }
    
    var onPublish: () async -> Void = {}
    
    @State private var walk: Walk?
    @State private var route: [[Double]] = []
    @State private var title = ""
    @State private var description = ""
    @State private var photos: [Photo] = []
    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var isLoadingPhotos = false
    @State private var isPublishing = false
    @State private var alert: AppAlert?
    
    @Environment(\.dismiss) private var dismiss
    @Environment(Router.self) private var router
    @Environment(AppSession.self) private var session
    
    init(walk: Walk? = nil, onPublish: @escaping () async -> Void = {})
    {
        _walk = State(initialValue: walk)
        self.onPublish = onPublish
    }
    
    private var hasDraft: Bool
    {
        !title.trimmed.isEmpty || !description.trimmed.isEmpty || !photos.isEmpty
    }
    
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 20)
            {
                Text("Nueva publicación")
                    .font(Fonts.hand(28))
                    .foregroundStyle(Colors.darkGreen)
                    .accessibilityAddTraits(.isHeader)
                
                section(tr("Fotos")) { photoStrip }
                
                section(tr("Título"))
                {
                    SketchTextArea(placeholder: tr("Ponle un título"), text: $title, limit: 80, lines: 1...2)
                }
                
                section(tr("Descripción"))
                {
                    SketchTextArea(placeholder: tr("¿Qué tal ha ido? (opcional)"), text: $description, limit: 1000, lines: 4...10)
                }
                
                if !session.isShelter { section(tr("Paseo")) { walkSection } }
                
                PrimaryButton(title: tr("Publicar"), isLoading: isPublishing, action: publish)
                    .disabled(title.trimmed.isEmpty || isLoadingPhotos)
                    .opacity(title.trimmed.isEmpty || isLoadingPhotos ? 0.5 : 1)
                
                Text("Tu nombre y tu foto de perfil saldrán en la publicación. La verán los usuarios de WalkPaws.")
                    .font(Fonts.Manrope.regular(13))
                    .foregroundStyle(Colors.gray)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
            }
            .disabled(isPublishing)
            .padding(20)
        }
        .scrollDismissesKeyboard(.interactively)
        .detailScreen(canSwipeBack: !hasDraft && !isPublishing, onBack: close)
        .appAlert($alert)
        .task(id: pickerItems) { await loadPhotos() }
        .task(id: walk?.id) { await loadRoute() }
    }
    
    private func close()
    {
        guard !isPublishing else { return }
        
        if hasDraft
        {
            alert = .confirm(tr("¿Descartar publicación?"), message: tr("Perderás lo que has escrito."), accept: tr("Descartar"), cancel: tr("Seguir editando"), isDestructive: true) { dismiss() }
        }
        else { dismiss() }
    }
    
    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View
    {
        VStack(alignment: .leading, spacing: 8)
        {
            Text(title).font(Fonts.hand(19)).foregroundStyle(Colors.darkGreen)
            content()
        }
    }
    
    // MARK: - Photos
    private var photoStrip: some View
    {
        ScrollView(.horizontal, showsIndicators: false)
        {
            HStack(spacing: 12)
            {
                ForEach(photos) { thumbnail($0) }
                
                if photos.count < PostRequest.maxPhotos
                {
                    PhotosPicker(selection: $pickerItems, maxSelectionCount: PostRequest.maxPhotos - photos.count, selectionBehavior: .ordered, matching: .images)
                    {
                        VStack(spacing: 6)
                        {
                            if isLoadingPhotos { ProgressView().tint(Colors.darkGreen) }
                            else
                            {
                                Image(systemName: "camera.fill").font(.system(size: 22))
                                Text("Añadir fotos").font(Fonts.Manrope.bold(13))
                            }
                        }
                        .foregroundStyle(Colors.darkGreen)
                        .frame(width: 112, height: 112)
                        .sketchCard(fill: Colors.leaf, seed: 9)
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .disabled(isLoadingPhotos)
                }
            }
            .padding(.vertical, 4)
            .padding(.trailing, 4)
        }
        .scrollClipDisabled()
    }
    
    private func thumbnail(_ photo: Photo) -> some View
    {
        Color.clear
            .overlay { Image(uiImage: photo.image).resizable().scaledToFill() }
            .frame(width: 112, height: 112)
            .clipShape(SketchShape(radius: 18, seed: 5))
            .overlay { SketchShape(radius: 18, seed: 5).stroke(Colors.darkGreen, lineWidth: 1.8) }
            .overlay(alignment: .topTrailing)
            {
                Button { withAnimation { photos.removeAll { $0.id == photo.id } } } label:
                {
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Colors.beis)
                        .frame(width: 26, height: 26)
                        .background(Colors.darkGreen, in: .circle)
                        .padding(6)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Quitar foto")
            }
    }
    
    private func loadPhotos() async
    {
        guard !pickerItems.isEmpty else { return }
        isLoadingPhotos = true
        
        var failed = false
        var loaded: [Photo] = []
        
        for item in pickerItems
        {
            if let data = try? await item.loadTransferable(type: Data.self),
               let jpeg = await Task.detached(operation: { ImageResizer.jpeg(from: data, maxSize: 1600) }).value,
               let image = UIImage(data: jpeg)
            {
                loaded.append(Photo(data: jpeg, image: image))
            }
            else { failed = true }
        }
        
        guard !Task.isCancelled else { return }
        
        photos += loaded.prefix(PostRequest.maxPhotos - photos.count)
        isLoadingPhotos = false
        pickerItems = []
        
        if failed { alert = AppAlert(title: tr("Foto no disponible"), message: tr("Alguna foto no se pudo abrir. Prueba con otra.")) }
    }
    
    // MARK: - Walk
    private func pickWalk()
    {
        router.open { WalkPickerView { walk = $0 } }
    }
    
    @ViewBuilder
    private var walkSection: some View
    {
        if let walk
        {
            VStack(spacing: 12)
            {
                WalkHighlight(dog: walk.dog, shelter: walk.shelter, meters: walk.distance_m, duration: walk.duration, route: route)
                
                HStack(spacing: 24)
                {
                    link(tr("Cambiar paseo")) { pickWalk() }
                    link(tr("Quitar")) { withAnimation { self.walk = nil } }
                }
            }
            .padding(16)
            .sketchCard(seed: 45)
        }
        else
        {
            Button { pickWalk() } label:
            {
                Label("Elegir un paseo de mi historial", systemImage: "pawprint.fill")
                    .font(Fonts.Manrope.bold(15))
                    .foregroundStyle(Colors.darkGreen)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .sketchCard(fill: Colors.softYellow, seed: 19)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
    }
    
    private func link(_ title: String, action: @escaping () -> Void) -> some View
    {
        Button(title, action: action)
            .font(Fonts.Manrope.bold(14))
            .foregroundStyle(Colors.green)
            .underline()
    }
    
    /// El mapa solo sale en los paseos que tienen el recorrido guardado.
    private func loadRoute() async
    {
        route = []
        guard let walk else { return }
        route = (try? await WalkRequest.shared.getRoute(walk.id)) ?? []
    }
    
    // MARK: - Publish
    private func publish()
    {
        isPublishing = true
        
        Task
        {
            defer { isPublishing = false }
            
            do
            {
                let text = description.trimmed
                try await PostRequest.shared.publish(title: title.trimmed, description: text.isEmpty ? nil : text, photos: photos.map(\.data), walkId: walk?.id)
                await onPublish()
                dismiss()
            }
            catch
            {
                print("ERROR PUBLISH:", error)
                alert = AppAlert(title: tr("No se pudo publicar"), message: tr("Revisa tu conexión e inténtalo de nuevo."))
            }
        }
    }
}

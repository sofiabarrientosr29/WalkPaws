import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

struct CreatePostView: View
{
    var onPublish: () async -> Void = {}
    
    @State private var walk: Walk?
    @State private var route: [[Double]] = []
    @State private var title = ""
    @State private var description = ""
    @State private var media: [PostMedia] = []
    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var isLoadingMedia = false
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
        !title.trimmed.isEmpty || !description.trimmed.isEmpty || !media.isEmpty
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
                
                section(tr("Fotos y vídeos"))
                {
                    mediaStrip
                    
                    Text("De cada vídeo se suben los primeros \(VideoCompressor.maxSeconds) segundos.")
                        .font(Fonts.Manrope.regular(13))
                        .foregroundStyle(Colors.gray)
                }
                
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
                    .disabled(title.trimmed.isEmpty || isLoadingMedia)
                    .opacity(title.trimmed.isEmpty || isLoadingMedia ? 0.5 : 1)
                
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
        .task(id: pickerItems) { await loadMedia() }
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
    
    // MARK: - Photos and videos
    private var mediaStrip: some View
    {
        ScrollView(.horizontal, showsIndicators: false)
        {
            HStack(spacing: 12)
            {
                ForEach(media) { thumbnail($0) }
                
                if media.count < PostRequest.maxMedia
                {
                    PhotosPicker(selection: $pickerItems, maxSelectionCount: PostRequest.maxMedia - media.count, selectionBehavior: .ordered, matching: .any(of: [.images, .videos]))
                    {
                        VStack(spacing: 6)
                        {
                            if isLoadingMedia { ProgressView().tint(Colors.darkGreen) }
                            else
                            {
                                Image(systemName: "camera.fill").font(.system(size: 22))
                                Text("Añadir").font(Fonts.Manrope.bold(13))
                            }
                        }
                        .foregroundStyle(Colors.darkGreen)
                        .frame(width: 112, height: 112)
                        .sketchCard(fill: Colors.leaf, seed: 9)
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .disabled(isLoadingMedia)
                }
            }
            .padding(.vertical, 4)
            .padding(.trailing, 4)
        }
        .scrollClipDisabled()
    }
    
    private func thumbnail(_ item: PostMedia) -> some View
    {
        Color.clear
            .overlay { Image(uiImage: item.preview).resizable().scaledToFill() }
            .frame(width: 112, height: 112)
            .clipShape(SketchShape(radius: 18, seed: 5))
            .overlay { SketchShape(radius: 18, seed: 5).stroke(Colors.darkGreen, lineWidth: 1.8) }
            .overlay(alignment: .bottomLeading)
            {
                if item.kind == .video
                {
                    Image(systemName: "video.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Colors.beis)
                        .frame(width: 34, height: 24)
                        .background(Colors.darkGreen, in: .capsule)
                        .padding(8)
                }
            }
            .overlay(alignment: .topTrailing)
            {
                Button { withAnimation { media.removeAll { $0.id == item.id } } } label:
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
                .accessibilityLabel(item.kind == .video ? tr("Quitar vídeo") : tr("Quitar foto"))
            }
    }
    
    private func loadMedia() async
    {
        guard !pickerItems.isEmpty else { return }
        isLoadingMedia = true
        
        var failed = false
        var hasExtraVideos = false
        var loaded: [PostMedia] = []
        
        for item in pickerItems
        {
            if item.isVideo, (media + loaded).count(where: { $0.kind == .video }) >= PostRequest.maxVideos { hasExtraVideos = true }
            else if let ready = await prepare(item) { loaded.append(ready) }
            else { failed = true }
        }
        
        guard !Task.isCancelled else { return }
        
        media += loaded.prefix(PostRequest.maxMedia - media.count)
        isLoadingMedia = false
        pickerItems = []
        
        if failed { alert = AppAlert(title: tr("Archivo no disponible"), message: tr("Alguna foto o vídeo no se pudo abrir. Prueba con otro.")) }
        else if hasExtraVideos { alert = AppAlert(title: tr("Demasiados vídeos"), message: tr("Puedes añadir hasta \(PostRequest.maxVideos) vídeos por publicación.")) }
    }
    
    private func prepare(_ item: PhotosPickerItem) async -> PostMedia?
    {
        if item.isVideo
        {
            guard let video = try? await item.loadTransferable(type: PickedVideo.self) else { return nil }
            defer { try? FileManager.default.removeItem(at: video.url) }
            return try? await VideoCompressor.media(from: video.url)
        }
        
        guard let data = try? await item.loadTransferable(type: Data.self),
              let jpeg = await Task.detached(operation: { ImageResizer.jpeg(from: data, maxSize: 1600) }).value,
              let image = UIImage(data: jpeg)
        else { return nil }
        
        return PostMedia(kind: .photo, data: jpeg, preview: image)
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
                try await PostRequest.shared.publish(title: title.trimmed, description: text.isEmpty ? nil : text, media: media, walkId: walk?.id)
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

private extension PhotosPickerItem
{
    /// Las Live Photos llevan un vídeo dentro, pero cuentan como foto.
    var isVideo: Bool
    {
        supportedContentTypes.contains { $0.conforms(to: .movie) } && !supportedContentTypes.contains { $0.conforms(to: .image) }
    }
}

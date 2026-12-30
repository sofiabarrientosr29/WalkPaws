import Combine
import PhotosUI
import SwiftUI

class CreatePostViewModel: BaseViewModel
{
    @Published var state = CreatePostState()
    
    let request = PostRequest()
    private let onPublish: () async -> Void
    
    
    // MARK: - Init
    init(walk: Walk? = nil, onPublish: @escaping () async -> Void = {})
    {
        self.onPublish = onPublish
        super.init()
        state.walk = walk
    }
    
    
    // MARK: - Methods
    func close()
    {
        guard !state.isPublishing else { return }
        
        if state.hasDraft
        {
            showAlert(.confirm(.discardPostQuestion, message: .loseWrittenText, accept: .discard, cancel: .keepEditing, isDestructive: true) { self.pop() })
        }
        else { pop() }
    }
    
    func loadMedia() async
    {
        guard !state.pickerItems.isEmpty else { return }
        state.isLoadingMedia = true
        
        var failed = false
        var hasExtraVideos = false
        var loaded: [PostMedia] = []
        
        for item in state.pickerItems
        {
            if item.isVideo, (state.media + loaded).count(where: { $0.kind == .video }) >= Constants.maxPostVideos { hasExtraVideos = true }
            else if let ready = await MediaLoader.load(item) { loaded.append(ready) }
            else { failed = true }
        }
        
        guard !Task.isCancelled else { return }
        
        state.media += loaded.prefix(Constants.maxPostMedia - state.media.count)
        state.isLoadingMedia = false
        state.pickerItems = []
        
        if failed { showAlert(title: .fileUnavailable, text: .someMediaNotOpened) }
        else if hasExtraVideos { showAlert(title: .tooManyVideos, text: .videosLimit(Constants.maxPostVideos)) }
    }
    
    // MARK: - Walk
    func pickWalk()
    {
        push(WalkPickerScreen { self.state.walk = $0 })
    }
    
    /// El mapa solo sale en los paseos que tienen el recorrido guardado.
    func loadRoute() async
    {
        state.route = []
        guard let walk = state.walk else { return }
        state.route = (try? await WalkRequest().getRoute(walk.id)) ?? []
    }
    
    // MARK: - Publish
    func publish()
    {
        state.isPublishing = true
        
        Task
        {
            defer { state.isPublishing = false }
            
            do
            {
                let text = state.description.trimmed
                try await request.publish(title: state.title.trimmed, description: text.isEmpty ? nil : text, media: state.media, walkId: state.walk?.id)
                await onPublish()
                pop()
            }
            catch
            {
                showError(error, title: .couldntPost)
            }
        }
    }
}

import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

struct CreatePostScreen: View
{
    @StateObject var viewModel: CreatePostViewModel
    
    
    // MARK: - Init
    init(walk: Walk? = nil, onPublish: @escaping () async -> Void = {})
    {
        _viewModel = StateObject(wrappedValue: CreatePostViewModel(walk: walk, onPublish: onPublish))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            CreatePostView(
                state: viewModel.state,
                onBack: viewModel.close,
                onMedia: viewModel.loadMedia,
                onRoute: viewModel.loadRoute,
                onWalk: viewModel.pickWalk,
                onPublish: viewModel.publish
            )
        }
    }
}


struct CreatePostView: View
{
    @ObservedObject var state: CreatePostState
    var onBack: () -> Void = {}
    var onMedia: () async -> Void = {}
    var onRoute: () async -> Void = {}
    var onWalk: () -> Void = {}
    var onPublish: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 20)
            {
                Text(.newPost)
                    .style(Styles.title3)
                    .accessibilityAddTraits(.isHeader)
                
                section(.photosAndVideos)
                {
                    PostMediaField(state: state)
                    
                    Text(.videoLengthLimit(VideoCompressor.maxSeconds))
                        .style(Styles.note)
                }
                
                section(.title)
                {
                    SketchTextArea(placeholder: .giveItATitle, text: $state.title, limit: 80, lines: 1...2)
                }
                
                section(.description)
                {
                    SketchTextArea(placeholder: .howDidItGoOptional, text: $state.description, limit: 1000, lines: 4...10)
                }
                
                if !state.session.isShelter { section(.walk) { PostWalkField(state: state, onWalk: onWalk) } }
                
                PrimaryButton(title: .post, isLoading: state.isPublishing, action: onPublish)
                    .disabled(state.title.trimmed.isEmpty || state.isLoadingMedia)
                    .opacity(state.title.trimmed.isEmpty || state.isLoadingMedia ? 0.5 : 1)
                
                Text(.postVisibilityInfo)
                    .style(Styles.note)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
            }
            .disabled(state.isPublishing)
            .padding(20)
        }
        .scrollDismissesKeyboard(.interactively)
        .detailScreen(canSwipeBack: !state.hasDraft && !state.isPublishing, onBack: onBack)
        .task(id: state.pickerItems) { await onMedia() }
        .task(id: state.walk?.id) { await onRoute() }
    }
    
    private func section(_ title: LocalizedStringResource, @ViewBuilder content: () -> some View) -> some View
    {
        VStack(alignment: .leading, spacing: 8)
        {
            Text(title).font(Fonts.hand(19)).foregroundStyle(Colors.darkGreen)
            content()
        }
    }
}


// MARK: - Preview
#Preview { CreatePostView(state: CreatePostState()) }

import SwiftUI

/// Perfil de otra persona: solo lo que ella comparte.
struct UserProfileScreen: View
{
    @StateObject var viewModel: UserProfileViewModel
    
    
    // MARK: - Init
    init(profile: PublicProfile)
    {
        _viewModel = StateObject(wrappedValue: UserProfileViewModel(profile: profile))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            UserProfileView(
                state: viewModel.state,
                posts: viewModel.posts.state,
                list: PostList(viewModel: viewModel.posts, opensAuthor: false).any,
                onRefresh: viewModel.load,
                onFollow: viewModel.toggleFollow,
                onMessage: viewModel.message,
                onUnblock: viewModel.unblock,
                onFollows: viewModel.openFollows,
                onOptions: viewModel.showOptions
            )
        }
        .task { await viewModel.load() }
    }
}


struct UserProfileView: View
{
    @ObservedObject var state: UserProfileState
    @ObservedObject var posts: SocialState
    var list: AnyView = EmptyView().any
    var onRefresh: () async -> Void = {}
    var onFollow: () -> Void = {}
    var onMessage: () -> Void = {}
    var onUnblock: () -> Void = {}
    var onFollows: (FollowKind) -> Void = { _ in }
    var onOptions: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            UserProfileHeader(state: state, onFollow: onFollow, onMessage: onMessage, onUnblock: onUnblock, onFollows: onFollows)
            
            VStack(spacing: 20)
            {
                HStack(spacing: 10)
                {
                    ForEach(UserProfileTab.allCases, id: \.self)
                    {
                        item in
                        Button { state.tab = item } label: { SketchChip(title: item.title, isOn: state.tab == item) }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(state.tab == item ? .isSelected : [])
                    }
                }
                .minimumScaleFactor(0.8)
                
                UserProfileHistory(state: state, posts: posts, list: list)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 28)
        }
        .detailScreen(isFloating: true)
        {
            if state.currentUserId != nil, !state.isMe
            {
                Button(action: onOptions) { CircleIcon(icon: .icnMore) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(.moreOptions)
            }
        }
        .refreshable { await onRefresh() }
    }
}


// MARK: - Preview
#Preview { UserProfileView(state: UserProfileState(), posts: SocialState()) }

import SwiftUI

struct SocialScreen: View
{
    @StateObject var viewModel: SocialViewModel
    @Binding var isScrolled: Bool
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            SocialView(
                state: viewModel.state,
                isScrolled: $isScrolled,
                onCreate: viewModel.create,
                onRefresh: viewModel.load,
                list: PostList(viewModel: viewModel).any
            )
        }
    }
}


struct SocialView: View
{
    @ObservedObject var state: SocialState
    @Binding var isScrolled: Bool
    var onCreate: () -> Void = {}
    var onRefresh: () async -> Void = {}
    var list: AnyView = EmptyView().any
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            LazyVStack(spacing: 18)
            {
                createButton
                filters
                content
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 28)
        }
        .refreshable { await onRefresh() }
        .onScrollGeometryChange(for: Bool.self, of: { $0.contentOffset.y > 0 }) { isScrolled = $1 }
        .task(id: state.filter) { await onRefresh() }
    }
    
    private var isShelter: Bool { AppSingleton.shared.isShelter }
    
    private var createButton: some View
    {
        Button(action: onCreate)
        {
            HStack(spacing: 14)
            {
                VStack(alignment: .leading, spacing: 2)
                {
                    Text(isShelter ? .tellUsYourNews : .tellUsYourWalk).style(Styles.section)
                    Text(isShelter ? .shareShelterNews : .shareMediaAndRoute).style(Styles.text3)
                }
                
                Spacer(minLength: 0)
                
                Image(.icnPlus)
                    .iconSize(26)
                    .foregroundStyle(Colors.beis)
                    .frame(width: 48, height: 48)
                    .background(Colors.orange, in: SketchShape(radius: 24, seed: 3))
            }
            .padding(16)
            .sketchCard(fill: Colors.softOrange, seed: 33)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(.createPost)
    }
    
    private var filters: some View
    {
        ScrollView(.horizontal, showsIndicators: false)
        {
            HStack(spacing: 10)
            {
                ForEach(PostFilter.allCases, id: \.self)
                {
                    filter in
                    let isOn = state.filter == filter
                    
                    Button { state.filter = filter } label: { SketchChip(title: filter.title, isOn: isOn) }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
            .padding(.vertical, 2)
        }
        .scrollClipDisabled()
    }
    
    @ViewBuilder
    private var content: some View
    {
        if state.isLoading
        {
            ProgressView().tint(Colors.darkGreen).padding(.top, 60)
        }
        else if state.hasError, state.posts.isEmpty
        {
            DoodleMessage(image: .dogSearch, title: .weLostTheTrail, message: .postsNotLoadedRetry)
                .padding(.top, 30)
        }
        else if state.posts.isEmpty
        {
            DoodleMessage(image: .dogSit, title: .noPostsYet, message: emptyMessage)
                .padding(.top, 30)
        }
        
        list
    }
    
    private var emptyMessage: LocalizedStringResource
    {
        switch state.filter
        {
        case .all: .beFirstToShare
        case .following: .followedPostsHere
        case .mine: isShelter ? .shareShelterNews : .shareFirstWalk
        }
    }
}


// MARK: - Preview
#Preview { SocialView(state: SocialState(), isScrolled: .constant(false)) }

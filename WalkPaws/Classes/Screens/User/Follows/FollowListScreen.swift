import SwiftUI

/// Las personas que sigo o que me siguen. Solo la ve cada uno en su perfil.
struct FollowListScreen: View
{
    @StateObject var viewModel: FollowListViewModel
    
    
    // MARK: - Init
    init(kind: FollowKind)
    {
        _viewModel = StateObject(wrappedValue: FollowListViewModel(kind: kind))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            FollowListView(
                state: viewModel.state,
                onProfile: viewModel.openProfile
            )
        }
        .task { await viewModel.load() }
    }
}


struct FollowListView: View
{
    @ObservedObject var state: FollowListState
    var onProfile: (PublicProfile) -> Void = { _ in }
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            LazyVStack(alignment: .leading, spacing: 14)
            {
                Text(state.kind == .followers ? .followers : .following)
                    .style(Styles.title3)
                    .accessibilityAddTraits(.isHeader)
                
                if state.hasError
                {
                    DoodleMessage(image: .dogSearch, title: .couldntLoad, message: .checkYourConnection)
                }
                else if let profiles = state.profiles
                {
                    if profiles.isEmpty
                    {
                        DoodleMessage(image: .dogSit, title: .nobodyHereYet, message: state.kind == .followers ? .followersHere : .findPeople)
                            .frame(maxWidth: .infinity)
                    }
                    
                    ForEach(profiles) { row($0) }
                }
                else { ProgressView().tint(Colors.darkGreen).frame(maxWidth: .infinity).padding(.top, 60) }
            }
            .padding(20)
        }
        .detailScreen()
    }
    
    private func row(_ profile: PublicProfile) -> some View
    {
        Button { onProfile(profile) } label:
        {
            HStack(spacing: 12)
            {
                UserAvatar(name: profile.name, url: profile.avatarPath.flatMap { state.avatarURLs[$0] }, size: 50)
                
                VStack(alignment: .leading, spacing: 0)
                {
                    Text(profile.name).style(Styles.cellTitle)
                    if let city = profile.city { Text(city).style(Styles.detail3) }
                }
                .lineLimit(1)
                
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.system(size: 14, weight: .bold)).foregroundStyle(Colors.green)
            }
            .padding(12)
            .sketchCard(seed: UInt64(profile.name.count + 20))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}


// MARK: - Preview
#Preview { FollowListView(state: FollowListState()) }

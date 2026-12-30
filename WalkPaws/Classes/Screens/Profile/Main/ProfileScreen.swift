import SwiftUI

struct ProfileScreen: View
{
    @StateObject var viewModel: ProfileViewModel
    @Binding var isScrolled: Bool
    let onWalk: () -> Void
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            ProfileView(
                state: viewModel.state,
                isScrolled: $isScrolled,
                onWalk: onWalk,
                onRefresh: viewModel.load,
                onDog: viewModel.openDog,
                onFollows: viewModel.openFollows,
                onEdit: viewModel.edit,
                onMessages: viewModel.openMessages,
                onWalkDetail: viewModel.openWalk,
                onWalksPublic: viewModel.setWalksPublic,
                onReports: viewModel.openReports,
                onLogout: viewModel.confirmLogout
            )
        }
        .task { await viewModel.load() }
    }
}


struct ProfileView: View
{
    @ObservedObject var state: ProfileState
    @Binding var isScrolled: Bool
    var onWalk: () -> Void = {}
    var onRefresh: () async -> Void = {}
    var onDog: (Dog?, Shelter?) -> Void = { _, _ in }
    var onFollows: (FollowKind) -> Void = { _ in }
    var onEdit: () -> Void = {}
    var onMessages: () -> Void = {}
    var onWalkDetail: (Walk) -> Void = { _ in }
    var onWalksPublic: (Bool) -> Void = { _ in }
    var onReports: () -> Void = {}
    var onLogout: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            if let profile = state.profile { ProfileHeader(state: state, profile: profile, onFollows: onFollows, onEdit: onEdit, onMessages: onMessages) }
            
            VStack(spacing: 20)
            {
                if let profile = state.profile
                {
                    ProfileTotals(state: state)
                    ProfilePoints(state: state)
                    ProfileHistory(state: state, onWalk: onWalk, onWalkDetail: onWalkDetail, onDog: onDog)
                    ProfileSettings(state: state, profile: profile, onWalksPublic: onWalksPublic, onBlocked: { onFollows(.blocked) }, onReports: onReports)
                }
                else if state.hasError
                {
                    DoodleMessage(image: .dogSearch, title: .weLostTheTrail, message: .profileNotLoadedRetry)
                        .padding(.top, 40)
                }
                else
                {
                    ProgressView().tint(Colors.darkGreen).padding(.top, 120)
                }
                
                if state.hasLoaded
                {
                    LogoutButton(action: onLogout)
                        .padding(.top, 8)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 20)
            .padding(.top, 18)
            .padding(.bottom, 28)
        }
        .refreshable { await onRefresh() }
        .onScrollGeometryChange(for: Bool.self, of: { $0.contentOffset.y > 0 }) { isScrolled = $1 }
    }
}


// MARK: - Preview
#Preview { ProfileView(state: ProfileState(), isScrolled: .constant(false)) }

import SwiftUI

/// Seguidores y seguidos de una cuenta, o las que he bloqueado.
struct FollowListScreen: View
{
    @StateObject var viewModel: FollowListViewModel
    
    
    // MARK: - Init
    init(userId: UUID, kind: FollowKind)
    {
        _viewModel = StateObject(wrappedValue: FollowListViewModel(userId: userId, kind: kind))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            FollowListView(
                state: viewModel.state,
                onAuthor: viewModel.openAuthor
            )
        }
        .task { await viewModel.load() }
    }
}


struct FollowListView: View
{
    @ObservedObject var state: FollowListState
    var onAuthor: (Author) -> Void = { _ in }
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            LazyVStack(alignment: .leading, spacing: 14)
            {
                Text(state.kind.title).style(Styles.title3).accessibilityAddTraits(.isHeader)
                
                if state.hasError
                {
                    DoodleMessage(image: .dogSearch, title: .couldntLoad, message: .checkYourConnection)
                }
                else if let accounts = state.accounts
                {
                    if accounts.isEmpty
                    {
                        DoodleMessage(image: .dogSit, title: .nobodyHereYet, message: state.kind.emptyMessage)
                            .frame(maxWidth: .infinity)
                    }
                    
                    ForEach(accounts)
                    {
                        account in
                        Button { if let author = account.author { onAuthor(author) } } label: { AccountRow(account: account) }
                            .buttonStyle(.plain)
                    }
                }
                else { ProgressView().tint(Colors.darkGreen).frame(maxWidth: .infinity).padding(.top, 60) }
            }
            .padding(20)
        }
        .detailScreen()
    }
}


// MARK: - Preview
#Preview { FollowListView(state: FollowListState()) }

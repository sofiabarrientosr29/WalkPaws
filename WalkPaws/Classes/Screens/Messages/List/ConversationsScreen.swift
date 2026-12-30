import SwiftUI

/// Las conversaciones abiertas, primero la más reciente.
struct ConversationsScreen: View
{
    @StateObject var viewModel = ConversationsViewModel()
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            ConversationsView(
                state: viewModel.state,
                onOpen: viewModel.open,
                onRefresh: viewModel.load
            )
        }
        .task { await viewModel.load() }
    }
}


struct ConversationsView: View
{
    @ObservedObject var state: ConversationsState
    var onOpen: (Conversation) -> Void = { _ in }
    var onRefresh: () async -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            LazyVStack(alignment: .leading, spacing: 12)
            {
                Text(.messages).style(Styles.title3).accessibilityAddTraits(.isHeader)
                
                if !state.store.requests.isEmpty
                {
                    DetailSection(title: .messageRequests) { ForEach(state.store.requests) { row($0) } }.padding(.bottom, 14)
                }
                
                if !state.store.chats.isEmpty { ForEach(state.store.chats) { row($0) } }
                else if !state.store.requests.isEmpty { EmptyView() }
                else if state.store.hasError
                {
                    DoodleMessage(image: .dogSearch, title: .couldntLoad, message: .checkYourConnection).frame(maxWidth: .infinity)
                    PrimaryButton(title: .tryAgain) { Task { await onRefresh() } }
                }
                else if state.store.hasLoaded
                {
                    DoodleMessage(image: .dogSit, title: .noMessagesYet, message: state.session.isShelter ? .followersCanWrite : .followToWrite)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 30)
                }
                else { ProgressView().tint(Colors.darkGreen).frame(maxWidth: .infinity, minHeight: 200) }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .refreshable { await onRefresh() }
        .detailScreen()
    }
    
    private func row(_ conversation: Conversation) -> some View
    {
        let account = state.store.accounts[conversation.userId]
        let name = account?.name ?? tr(.walkpawsUser)
        let isSent = conversation.senderId != conversation.userId
        
        return Button { onOpen(conversation) } label:
        {
            HStack(spacing: 12)
            {
                UserAvatar(name: name, url: account?.avatarURL, size: 52)
                
                VStack(alignment: .leading, spacing: 1)
                {
                    HStack
                    {
                        Text(name).style(Styles.cellTitle)
                        Spacer(minLength: 6)
                        Text(conversation.createdAt, format: .relative(presentation: .named, unitsStyle: .abbreviated)).style(Styles.date).fixedSize()
                    }
                    
                    HStack(spacing: 8)
                    {
                        Text(conversation.isRequest ? .wantsToTalk : isSent ? .youWrote(conversation.preview) : .text(conversation.preview)).style(conversation.unread > 0 ? Styles.message : Styles.detail2)
                        Spacer(minLength: 0)
                        if conversation.unread > 0 { CountBadge(count: conversation.unread) }
                    }
                }
                .lineLimit(1)
            }
            .padding(12)
            .sketchCard(fill: conversation.unread > 0 ? Colors.softYellow : account?.isShelter == true ? Colors.leaf : .white, seed: UInt64(name.count + 20))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
}


// MARK: - Preview
#Preview { ConversationsView(state: ConversationsState()) }

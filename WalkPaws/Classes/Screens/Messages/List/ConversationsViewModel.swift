import Combine

class ConversationsViewModel: BaseViewModel
{
    @Published var state = ConversationsState()
    
    
    // MARK: - Methods
    func load() async
    {
        await MessageManager.shared.load()
    }
    
    func open(_ conversation: Conversation)
    {
        openChat(state.store.accounts[conversation.userId] ?? Account(id: conversation.userId))
    }
}

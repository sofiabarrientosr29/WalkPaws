import Combine

@MainActor
class ConversationsState: ObservableObject
{
    let store = MessageManager.shared
    let session = AppSingleton.shared
}

import Combine
import PhotosUI
import SwiftUI

@MainActor
class ChatState: ObservableObject
{
    /// Con quién se habla.
    @Published var account = Account()
    /// `nil` mientras carga.
    @Published var messages: [ChatMessage]?
    @Published var mediaURLs: [String: URL] = [:]
    @Published var hasError = false
    @Published var text = ""
    @Published var pickerItems: [PhotosPickerItem] = []
    @Published var isSending = false
    @Published var isSendingMedia = false
    @Published var isAnswering = false
    
    let store = MessageManager.shared
    
    
    // MARK: - Others
    var conversation: Conversation? { store.conversation(with: account.id) }
    
    /// Me han escrito y todavía no he dicho si quiero hablar, o dije que no.
    var needsAnswer: Bool { conversation.map { !$0.isMine && $0.status != .accepted } ?? false }
    
    /// He escrito yo primero y la otra cuenta aún no ha aceptado.
    var isWaiting: Bool { conversation.map { $0.isMine && $0.status != .accepted } ?? false }
    
    /// Mientras se espera solo se pueden mandar unos pocos.
    var canWrite: Bool { !isWaiting || (messages?.count ?? 0) < Constants.maxPendingMessages }
    
    /// Se enseña el día encima del primer mensaje de cada uno.
    func startsDay(_ index: Int) -> Bool
    {
        guard let messages, index > 0 else { return true }
        return !Calendar.current.isDate(messages[index].createdAt, inSameDayAs: messages[index - 1].createdAt)
    }
}

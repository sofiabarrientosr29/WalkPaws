import Foundation
import Observation

/// Las conversaciones de la cuenta, cuántos mensajes quedan por leer y a quién ha bloqueado.
@MainActor
@Observable
final class MessageManager
{
    private(set) static var shared = MessageManager()
    static func reset() { shared = MessageManager() }
    
    private(set) var conversations: [Conversation] = []
    /// Con quién se habla.
    private(set) var accounts: [UUID: Account] = [:]
    private(set) var blockedIds: Set<UUID> = []
    private(set) var hasLoaded = false
    private(set) var hasError = false
    
    var unread: Int { visible.reduce(0) { $0 + $1.unread } }
    var requests: [Conversation] { conversations.filter(\.isRequest) }
    var chats: [Conversation] { visible.filter { !$0.isRequest } }
    
    /// Las rechazadas no se enseñan.
    private var visible: [Conversation] { conversations.filter { $0.status != .declined } }
    
    
    // MARK: - Methods
    func load() async
    {
        do
        {
            let list = try await MessageRequest().getConversations()
            
            // Solo se piden cuando aparece alguien nuevo.
            let ids = Set(list.map(\.userId)).subtracting(accounts.keys)
            for account in try await AccountRequest().getAccounts(Array(ids)) { accounts[account.id] = account }
            
            conversations = list
            hasLoaded = true
            hasError = false
        }
        catch
        {
            guard !Task.isCancelled else { return }
            hasError = true
        }
    }
    
    func loadBlocked() async
    {
        if let ids = try? await AccountRequest().getBlockedIds() { blockedIds = Set(ids) }
    }
    
    func conversation(with userId: UUID) -> Conversation? { conversations.first { $0.userId == userId } }
}

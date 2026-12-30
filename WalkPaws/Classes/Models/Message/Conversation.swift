import Foundation

/// Conversación con otra cuenta y su último mensaje.
struct Conversation: Identifiable
{
    var id = UUID()
    /// La otra cuenta.
    var userId = UUID()
    /// La empecé yo.
    var isMine = false
    var status = ConversationStatus.pending
    var body = ""
    var mediaPath: String?
    var senderId = UUID()
    var createdAt = Date.now
    var unread = 0
    
    
    // MARK: - Mapping
    static func mapping(_ params: Params) -> Conversation
    {
        var conversation = Conversation()
        
        conversation.id = UUID(params["id"] as? String) ?? conversation.id
        conversation.userId = UUID(params["user_id"] as? String) ?? conversation.userId
        conversation.isMine = params["is_mine"] as? Bool ?? false
        conversation.status = ConversationStatus(rawValue: params["status"] as? String ?? "") ?? .pending
        conversation.body = params["body"] as? String ?? ""
        conversation.mediaPath = params["media_path"] as? String
        conversation.senderId = UUID(params["sender_id"] as? String) ?? conversation.senderId
        conversation.createdAt = (params["created_at"] as? String)?.toDate() ?? conversation.createdAt
        conversation.unread = params["unread"] as? Int ?? 0
        
        return conversation
    }
    
    static func mappingArray(_ params: [Params]) -> [Conversation]
    {
        params.map { Conversation.mapping($0) }
    }
    
    
    // MARK: - Others
    /// Alguien quiere hablar conmigo y aún no he respondido.
    var isRequest: Bool { !isMine && status == .pending }
    
    var preview: String
    {
        guard let mediaPath else { return body }
        return tr(mediaPath.hasSuffix("mp4") ? .video : .photo)
    }
}

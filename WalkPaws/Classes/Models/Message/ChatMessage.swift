import Foundation

struct ChatMessage: Identifiable, Equatable
{
    var id = UUID()
    var senderId = UUID()
    var body = ""
    /// Foto o vídeo.
    var mediaPath: String?
    var createdAt = Date.now
    /// Cuándo lo vio la otra persona.
    var readAt: Date?
    
    
    // MARK: - Mapping
    static func mapping(_ params: Params) -> ChatMessage
    {
        var message = ChatMessage()
        
        message.id = UUID(params["id"] as? String) ?? message.id
        message.senderId = UUID(params["sender_id"] as? String) ?? message.senderId
        message.body = params["body"] as? String ?? ""
        message.mediaPath = params["media_path"] as? String
        message.createdAt = (params["created_at"] as? String)?.toDate() ?? message.createdAt
        message.readAt = (params["read_at"] as? String)?.toDate()
        
        return message
    }
    
    static func mappingArray(_ params: [Params]) -> [ChatMessage]
    {
        params.map { ChatMessage.mapping($0) }
    }
}

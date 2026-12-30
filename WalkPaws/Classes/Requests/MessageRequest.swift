import Foundation
import Supabase

/// Mensajes entre dos cuentas. Supabase comprueba quién puede escribir a quién.
class MessageRequest: Request
{
    static let path = "chat_messages"
    static let files = "chat"
    
    
    // MARK: - Methods
    /// Primero la más reciente.
    func getConversations() async throws -> [Conversation]
    {
        Conversation.mappingArray(try await getArray(client.rpc("get_chats")))
    }
    
    /// Los últimos 200, del más antiguo al más nuevo.
    func getMessages(_ conversationId: UUID) async throws -> [ChatMessage]
    {
        let params = try await getArray(client
            .from(Self.path)
            .select("id, sender_id, body, media_path, created_at, read_at")
            .eq("conversation_id", value: conversationId.uuidString)
            .order("created_at", ascending: false)
            .limit(200))
        
        return ChatMessage.mappingArray(params).reversed()
    }
    
    func getMediaURLs(_ paths: [String]) async throws -> [String: URL]
    {
        try await signedURLs(paths, bucket: Self.files)
    }
    
    // MARK: - Send
    func send(_ body: String, to userId: UUID) async throws
    {
        try await send(body, mediaPath: nil, to: userId)
    }
    
    /// Solo en conversaciones aceptadas.
    func send(_ media: PostMedia, conversationId: UUID, to userId: UUID) async throws
    {
        let myId = try await getUserId()
        let path = "\(conversationId.uuidString)/\(myId.uuidString)/\(UUID().uuidString).\(media.fileExtension)".lowercased()
        try await upload(media.data, to: path, bucket: Self.files, contentType: media.contentType)
        
        do { try await send("", mediaPath: path, to: userId) }
        catch
        {
            await removeFiles([path], bucket: Self.files)
            throw error
        }
    }
    
    private func send(_ body: String, mediaPath: String?, to userId: UUID) async throws
    {
        try await makeRequest(client.rpc("send_chat_message", params: [
            "p_user_id": AnyJSON.string(userId.uuidString),
            "p_body": .string(body),
            "p_media_path": mediaPath.map(AnyJSON.string) ?? .null
        ]))
    }
    
    // MARK: - Answer
    func answer(_ conversationId: UUID, accept: Bool) async throws
    {
        try await makeRequest(client.rpc("answer_conversation", params: ["p_id": AnyJSON.string(conversationId.uuidString), "p_accept": .bool(accept)]))
    }
    
    func markRead(_ conversationId: UUID) async throws
    {
        try await makeRequest(client.rpc("read_chat", params: ["p_id": conversationId.uuidString]))
    }
}

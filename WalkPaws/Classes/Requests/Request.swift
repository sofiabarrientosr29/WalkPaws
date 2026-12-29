import Foundation
import Supabase

/// Peticiones de WalkPaws. Devuelven `Params`, que cada modelo convierte en su `mapping`.
class Request: BaseRequest
{
    // MARK: - Methods
    func getArray(_ query: PostgrestBuilder) async throws -> [Params]
    {
        try await getValue(query)
    }
    
    func getObject(_ query: PostgrestBuilder) async throws -> Params
    {
        try await getValue(query)
    }
    
    func getValue<T>(_ query: PostgrestBuilder) async throws -> T
    {
        let data = try await makeRequest(query)
        guard let value = try? JSONSerialization.jsonObject(with: data, options: .fragmentsAllowed) as? T else { throw AppError(code: .unknown) }
        return value
    }
    
    func getUserId() async throws -> UUID
    {
        try await makeRequest { try await client.auth.user().id }
    }
    
    // MARK: - Files
    func upload(_ data: Data, to path: String, bucket: String, contentType: String) async throws
    {
        try await makeRequest { try await client.storage.from(bucket).upload(path, data: data, options: FileOptions(contentType: contentType)) }
    }
    
    /// Si no se pueden borrar no pasa nada: ya no se usan.
    func removeFiles(_ paths: [String], bucket: String) async
    {
        guard !paths.isEmpty else { return }
        _ = try? await makeRequest { try await client.storage.from(bucket).remove(paths: paths) }
    }
}

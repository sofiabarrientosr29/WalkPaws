import Foundation
import Supabase

/// Base de todas las peticiones. Todas pasan por `makeRequest`, que renueva la sesión si ha caducado y convierte cualquier fallo en `AppError`.
@MainActor
class BaseRequest
{
    let client = SupabaseManager.shared.client
    
    
    // MARK: - Methods
    /// Para las tablas y las funciones de Supabase. Devuelve la respuesta sin convertir.
    @discardableResult
    func makeRequest(_ query: PostgrestBuilder) async throws -> Data
    {
        try await makeRequest { try await query.execute().data }
    }
    
    /// Para lo demás: sesión, archivos y funciones.
    @discardableResult
    func makeRequest<T>(refreshSession: Bool = true, _ action: () async throws -> T) async throws -> T
    {
        do
        {
            return try await action()
        }
        catch
        {
            let appError = AppError(error)
            
            if appError.code == .sessionExpired, refreshSession, await updateSession()
            {
                return try await makeRequest(refreshSession: false, action)
            }
            
            if !Task.isCancelled { print("ERROR \(type(of: self)):", error) }
            throw appError
        }
    }
    
    
    // MARK: - Session
    private func updateSession() async -> Bool
    {
        (try? await client.auth.refreshSession()) != nil
    }
}

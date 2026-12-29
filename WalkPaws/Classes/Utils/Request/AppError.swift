import Foundation
import Supabase

/// Error de cualquier petición, con el texto listo para enseñarlo en una alerta.
struct AppError: Error
{
    let code: ErrorCode
    let text: LocalizedStringResource
    
    
    // MARK: - Init
    init(code: ErrorCode, text: LocalizedStringResource? = nil)
    {
        self.code = code
        self.text = text ?? code.text
    }
    
    init(_ error: Error)
    {
        switch error
        {
        case let error as AppError: self = error
        case let error as PostgrestError: self.init(code: AppError.code(of: error))
        case let error as AuthError: self.init(code: .unknown, text: .text(error.localizedDescription))
        case let error as URLError where AppError.connectionErrors.contains(error.code): self.init(code: .noInternet)
        default: self.init(code: .unknown)
        }
    }
    
    
    // MARK: - Others
    private static let connectionErrors: [URLError.Code] = [.notConnectedToInternet, .networkConnectionLost, .dataNotAllowed, .timedOut]
    /// Lo que responde Supabase cuando la sesión ha caducado.
    private static let sessionErrors = ["PGRST301", "PGRST303"]
    
    private static func code(of error: PostgrestError) -> ErrorCode
    {
        if let code = error.code, sessionErrors.contains(code) { return .sessionExpired }
        return ErrorCode(rawValue: error.message) ?? .unknown
    }
}

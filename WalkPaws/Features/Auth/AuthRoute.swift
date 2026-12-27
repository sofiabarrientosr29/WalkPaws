import Foundation

enum AuthRoute: Hashable
{
    case login
    case register
    case recoverPassword(email: String)
    case code(email: String)
    case changePassword(email: String)
}

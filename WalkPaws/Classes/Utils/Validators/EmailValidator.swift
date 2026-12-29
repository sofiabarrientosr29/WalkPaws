import Foundation

enum EmailValidator
{
    static func isValid(_ email: String) -> Bool
    {
        email.range(of: #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#, options: .regularExpression) != nil
    }
}

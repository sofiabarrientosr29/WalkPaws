import Foundation

extension LocalizedStringResource
{
    /// Para lo que no se traduce, como el nombre de un perro, donde se espera un texto de la app.
    static func text(_ text: String) -> LocalizedStringResource
    {
        LocalizedStringResource(stringLiteral: text)
    }
}

/// Un texto de la app como `String`, en el idioma elegido. En `Text`, `Label` o `Button` no hace falta: basta con `Text(.dogs)`.
func tr(_ text: LocalizedStringResource) -> String
{
    var text = text
    text.locale = LanguageManager.shared.locale
    return String(localized: text)
}

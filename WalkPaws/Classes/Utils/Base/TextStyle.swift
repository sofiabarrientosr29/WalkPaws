import SwiftUI

/// Letra y color de un texto. Los de la app están en `Styles`.
struct TextStyle
{
    private(set) var font = Font.body
    private(set) var color = Color.primary
    
    func font(_ font: Font) -> TextStyle
    {
        var style = self
        style.font = font
        return style
    }
    
    func color(_ color: Color) -> TextStyle
    {
        var style = self
        style.color = color
        return style
    }
}

extension View
{
    func style(_ style: TextStyle) -> some View
    {
        font(style.font).foregroundStyle(style.color)
    }
}

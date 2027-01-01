import SwiftUI

/// Letra, tamaño y color de un texto. Los de la app están en `Styles`.
struct TextStyle
{
  private var typeface: (CGFloat) -> Font = { .system(size: $0) }
  private var size: CGFloat = 16
  private(set) var color = Color.primary
  
  var font: Font { typeface(size) }
  
  func font(_ typeface: @escaping (CGFloat) -> Font, size: CGFloat) -> TextStyle
  {
    var style = self
    style.typeface = typeface
    style.size = size
    return style
  }
  
  func size(_ size: CGFloat) -> TextStyle
  {
    var style = self
    style.size = size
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

extension Text
{
  /// Devuelve `Text` para poder usarlo dentro de otro texto.
  func style(_ style: TextStyle) -> Text
  {
    font(style.font).foregroundStyle(style.color)
  }
}

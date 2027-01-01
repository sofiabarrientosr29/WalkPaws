import SwiftUI

/// Letra y color de los textos de la app. Para otro tamaño o color: `Styles.button.size(17).color(Colors.beis)`.
enum Styles
{
  // MARK: - Títulos
  static let title1 = TextStyle()
    .font(Fonts.hand, size: 32)
    .color(Colors.darkGreen)
  
  static let title2 = TextStyle()
    .font(Fonts.hand, size: 30)
    .color(Colors.darkGreen)
  
  static let title3 = TextStyle()
    .font(Fonts.hand, size: 28)
    .color(Colors.darkGreen)
  
  static let section = TextStyle()
    .font(Fonts.hand, size: 22)
    .color(Colors.darkGreen)
  
  static let card = TextStyle()
    .font(Fonts.hand, size: 20)
    .color(Colors.darkGreen)
  
  static let cellTitle = TextStyle()
    .font(Fonts.hand, size: 18)
    .color(Colors.darkGreen)
  
  static let cellTitleSmall = TextStyle()
    .font(Fonts.hand, size: 17)
    .color(Colors.darkGreen)
  
  static let number = TextStyle()
    .font(Fonts.hand, size: 24)
    .color(Colors.darkGreen)
  
  
  // MARK: - Textos
  static let text1 = TextStyle()
    .font(Fonts.Manrope.medium, size: 16)
    .color(Colors.green)
  
  static let text2 = TextStyle()
    .font(Fonts.Manrope.medium, size: 15)
    .color(Colors.green)
  
  static let text3 = TextStyle()
    .font(Fonts.Manrope.medium, size: 14)
    .color(Colors.green)
  
  static let text4 = TextStyle()
    .font(Fonts.Manrope.medium, size: 13)
    .color(Colors.green)
  
  static let text5 = TextStyle()
    .font(Fonts.Manrope.medium, size: 12)
    .color(Colors.green)
  
  static let body1 = TextStyle()
    .font(Fonts.Manrope.medium, size: 15)
    .color(Colors.darkGreen)
  
  static let body2 = TextStyle()
    .font(Fonts.Manrope.medium, size: 14)
    .color(Colors.darkGreen)
  
  
  // MARK: - Detalles
  static let detail1 = TextStyle()
    .font(Fonts.Manrope.medium, size: 15)
    .color(Colors.gray)
  
  static let detail2 = TextStyle()
    .font(Fonts.Manrope.medium, size: 14)
    .color(Colors.gray)
  
  static let detail3 = TextStyle()
    .font(Fonts.Manrope.medium, size: 13)
    .color(Colors.gray)
  
  static let note = TextStyle()
    .font(Fonts.Manrope.regular, size: 13)
    .color(Colors.gray)
  
  static let date = TextStyle()
    .font(Fonts.Manrope.regular, size: 12)
    .color(Colors.gray)
  
  
  // MARK: - Botones y etiquetas
  static let button = TextStyle()
    .font(Fonts.Manrope.bold, size: 15)
    .color(Colors.darkGreen)
  
  static let value = TextStyle()
    .font(Fonts.Manrope.bold, size: 16)
    .color(Colors.darkGreen)
  
  static let message = TextStyle()
    .font(Fonts.Manrope.bold, size: 14)
    .color(Colors.darkGreen)
  
  static let tag = TextStyle()
    .font(Fonts.Manrope.bold, size: 13)
    .color(Colors.darkGreen)
  
  static let fieldLabel = TextStyle()
    .font(Fonts.Manrope.bold, size: 14)
    .color(Colors.green)
  
  static let link = TextStyle()
    .font(Fonts.Manrope.bold, size: 15)
    .color(Colors.gray)
}

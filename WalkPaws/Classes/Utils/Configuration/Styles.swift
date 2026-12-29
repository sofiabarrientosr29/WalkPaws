import SwiftUI

/// Letra y color de los textos que más se repiten.
enum Styles
{
    // MARK: - Títulos
    static let title1 = TextStyle()
        .font(Fonts.hand(32))
        .color(Colors.darkGreen)
    
    static let title2 = TextStyle()
        .font(Fonts.hand(30))
        .color(Colors.darkGreen)
    
    static let title3 = TextStyle()
        .font(Fonts.hand(28))
        .color(Colors.darkGreen)
    
    static let section = TextStyle()
        .font(Fonts.hand(22))
        .color(Colors.darkGreen)
    
    static let card = TextStyle()
        .font(Fonts.hand(20))
        .color(Colors.darkGreen)
    
    static let cellTitle = TextStyle()
        .font(Fonts.hand(18))
        .color(Colors.darkGreen)
    
    static let cellTitleSmall = TextStyle()
        .font(Fonts.hand(17))
        .color(Colors.darkGreen)
    
    static let number = TextStyle()
        .font(Fonts.hand(24))
        .color(Colors.darkGreen)
    
    
    // MARK: - Textos
    static let text1 = TextStyle()
        .font(Fonts.Manrope.medium(16))
        .color(Colors.green)
    
    static let text2 = TextStyle()
        .font(Fonts.Manrope.medium(15))
        .color(Colors.green)
    
    static let text3 = TextStyle()
        .font(Fonts.Manrope.medium(14))
        .color(Colors.green)
    
    static let text4 = TextStyle()
        .font(Fonts.Manrope.medium(13))
        .color(Colors.green)
    
    static let text5 = TextStyle()
        .font(Fonts.Manrope.medium(12))
        .color(Colors.green)
    
    static let body1 = TextStyle()
        .font(Fonts.Manrope.medium(15))
        .color(Colors.darkGreen)
    
    static let body2 = TextStyle()
        .font(Fonts.Manrope.medium(14))
        .color(Colors.darkGreen)
    
    
    // MARK: - Detalles
    static let detail1 = TextStyle()
        .font(Fonts.Manrope.medium(15))
        .color(Colors.gray)
    
    static let detail2 = TextStyle()
        .font(Fonts.Manrope.medium(14))
        .color(Colors.gray)
    
    static let detail3 = TextStyle()
        .font(Fonts.Manrope.medium(13))
        .color(Colors.gray)
    
    static let note = TextStyle()
        .font(Fonts.Manrope.regular(13))
        .color(Colors.gray)
    
    static let date = TextStyle()
        .font(Fonts.Manrope.regular(12))
        .color(Colors.gray)
    
    
    // MARK: - Botones y etiquetas
    static let button = TextStyle()
        .font(Fonts.Manrope.bold(15))
        .color(Colors.darkGreen)
    
    static let value = TextStyle()
        .font(Fonts.Manrope.bold(16))
        .color(Colors.darkGreen)
    
    static let message = TextStyle()
        .font(Fonts.Manrope.bold(14))
        .color(Colors.darkGreen)
    
    static let tag = TextStyle()
        .font(Fonts.Manrope.bold(13))
        .color(Colors.darkGreen)
    
    static let fieldLabel = TextStyle()
        .font(Fonts.Manrope.bold(14))
        .color(Colors.green)
    
    static let link = TextStyle()
        .font(Fonts.Manrope.bold(15))
        .color(Colors.gray)
}

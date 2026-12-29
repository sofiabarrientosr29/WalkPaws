import SwiftUI

enum Fonts
{
    /// Letra manuscrita para títulos. Viene incluida en iOS.
    static func hand(_ size: CGFloat) -> Font { .custom("ChalkboardSE-Bold", size: size) }
    
    /// Los archivos deben estar en Resources/Fonts/Manrope y declarados en Info.plist (UIAppFonts).
    enum Manrope
    {
        // El proyecto no incluye Manrope-Bold.ttf: se usa SemiBold, el peso más cercano.
        static func bold(_ size: CGFloat) -> Font { .custom("Manrope-SemiBold", size: size) }
        static func semiBold(_ size: CGFloat) -> Font { .custom("Manrope-SemiBold", size: size) }
        static func medium(_ size: CGFloat) -> Font { .custom("Manrope-Medium", size: size) }
        static func regular(_ size: CGFloat) -> Font { .custom("Manrope-Regular", size: size) }
        static func extraLight(_ size: CGFloat) -> Font { .custom("Manrope-ExtraLight", size: size) }
    }
}

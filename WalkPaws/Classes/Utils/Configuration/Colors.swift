import SwiftUI

enum Colors
{
    // Green
    static let darkGreen = Color(hex: 0x325A4B)
    static let green = Color(hex: 0x487162)
    static let lightGreen = Color(hex: 0x668369)
    static let lightGreenFooter = Color(hex: 0x84A888)
    static let superLightGreen = Color(hex: 0xE8ECE0)
    static let grayGreen = Color(hex: 0xDEDFD8)
    static let lightGreyGreen = Color(hex: 0x979891)
    
    // Acentos
    static let orange = Color(hex: 0xF08A3C)
    static let softOrange = Color(hex: 0xFCE6D0)
    static let yellow = Color(hex: 0xF9C74F)
    static let softYellow = Color(hex: 0xFDF0C8)
    static let leaf = Color(hex: 0xCFDCC3)
    static let coral = Color(hex: 0xF2837A)
    
    // Beis
    static let beis = Color(hex: 0xFCF7F1)
    static let separator = Color(hex: 0xEFEAE4)
    
    // Gray
    static let line = Color(hex: 0xD9D9D9)
    static let gray = Color(hex: 0x767771)
}

extension Color
{
    init(hex: UInt32)
    {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

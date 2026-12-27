import SwiftUI

/// Foto de perfil, o la inicial del nombre si no hay.
struct ProfileAvatar: View
{
    let image: UIImage?
    let name: String
    var size: CGFloat = 92
    
    var body: some View
    {
        Colors.softYellow
            .overlay
            {
                if let image
                {
                    Image(uiImage: image).resizable().scaledToFill()
                }
                else
                {
                    Text(name.prefix(1).uppercased())
                        .font(Fonts.hand(size * 0.43))
                        .foregroundStyle(Colors.darkGreen)
                }
            }
            .frame(width: size, height: size)
            .clipShape(SketchShape(radius: size / 2, seed: 7))
            .overlay { SketchShape(radius: size / 2, seed: 7).stroke(Colors.darkGreen, lineWidth: 2.2) }
            .accessibilityHidden(true)
    }
}

import SwiftUI

/// Dibujo con un mensaje, para pantallas vacías, errores y secciones por llegar.
struct DoodleMessage: View
{
    let image: DoodleArt.Drawing
    let title: String
    let message: String
    
    var body: some View
    {
        VStack(spacing: 6)
        {
            DoodleArt(image).frame(height: 150)
            
            Text(title)
                .font(Fonts.hand(22))
                .foregroundStyle(Colors.darkGreen)
            
            Text(message)
                .font(Fonts.Manrope.medium(15))
                .foregroundStyle(Colors.gray)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 30)
    }
}

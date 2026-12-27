import SwiftUI

/// Dibujo con un mensaje, para pantallas vacías, errores y secciones por llegar.
struct DoodleMessage: View
{
    let image: String
    let title: String
    let message: String
    
    var body: some View
    {
        VStack(spacing: 6)
        {
            Image(image)
                .resizable()
                .scaledToFit()
                .frame(height: 150)
                .accessibilityHidden(true)
            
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

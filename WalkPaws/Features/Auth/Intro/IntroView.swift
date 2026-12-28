import SwiftUI

/// Primera pantalla: se elige cómo participar o se entra con una cuenta.
struct IntroView: View
{
    let onUser: () -> Void
    let onShelter: () -> Void
    let onLogin: () -> Void
    
    var body: some View
    {
        VStack(spacing: 0)
        {
            Spacer()
            
            DoodleArt(.dogSit).frame(height: 150)
            
            Text("¿Quién eres?")
                .font(Fonts.hand(34))
                .foregroundStyle(Colors.darkGreen)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 14)
            
            VStack(spacing: 14)
            {
                option(tr("Quiero pasear perros"), color: Colors.beis, fill: Colors.darkGreen, seed: 12, action: onUser)
                option(tr("Somos un refugio"), color: Colors.darkGreen, fill: .white, seed: 34, action: onShelter)
            }
            .padding(.top, 28)
            
            Spacer()
            Spacer()
            
            Button(action: onLogin)
            {
                Text("¿Ya tienes cuenta? \(Text("Entrar").font(Fonts.Manrope.bold(16)).underline())")
                    .font(Fonts.Manrope.medium(16))
                    .foregroundStyle(Colors.darkGreen)
                    .frame(minHeight: 50)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 28)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Colors.beis)
    }
    
    private func option(_ title: String, color: Color, fill: Color, seed: UInt64, action: @escaping () -> Void) -> some View
    {
        Button(action: action)
        {
            Text(title)
                .font(Fonts.hand(20))
                .foregroundStyle(color)
                .frame(maxWidth: .infinity)
                .frame(height: 60)
                .sketchCard(fill: fill, stroke: Colors.darkGreen, radius: 20, seed: seed, offset: 0)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

#Preview { IntroView(onUser: {}, onShelter: {}, onLogin: {}) }

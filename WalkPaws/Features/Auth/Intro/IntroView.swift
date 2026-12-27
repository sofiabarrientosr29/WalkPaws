import SwiftUI

struct IntroView: View
{
    let onStart: () -> Void
    let onRegister: () -> Void
    
    var body: some View
    {
        GeometryReader
        {
            proxy in
            let imageHeight = proxy.size.height * 0.6
            
            ZStack(alignment: .top)
            {
                Image("img_intro")
                    .resizable()
                    .frame(width: proxy.size.width, height: imageHeight)
                    .accessibilityHidden(true)
                
                panel
                    .padding(.top, imageHeight - 40)
            }
        }
        .background(Colors.beis)
        .ignoresSafeArea()
    }
    
    private var panel: some View
    {
        VStack(alignment: .leading, spacing: 0)
        {
            Text("Paseos que cambian vidas")
                .font(Fonts.hand(30))
                .foregroundStyle(Colors.darkGreen)
                .accessibilityAddTraits(.isHeader)
            
            Text("Conecta con perros de refugios y ayúdales con el paseo que tanto necesitan")
                .font(Fonts.Manrope.bold(18))
                .foregroundStyle(Colors.green)
                .padding(.top, 10)
            
            PrimaryButton(title: "Comenzar", action: onStart)
                .padding(.top, 25)
            
            Spacer(minLength: 15)
            
            HStack(spacing: 7)
            {
                Text("¿Eres nuevo aquí?")
                    .font(Fonts.Manrope.bold(17))
                    .foregroundStyle(Colors.lightGreen)
                
                Button("Regístrate", action: onRegister)
                    .font(Fonts.Manrope.bold(15))
                    .foregroundStyle(Colors.darkGreen)
            }
            .frame(maxWidth: .infinity)
            .padding(.bottom, 32)
        }
        .padding(.top, 25)
        .padding(.horizontal, 40)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Colors.beis, in: .rect(topLeadingRadius: 35, topTrailingRadius: 35))
    }
}

#Preview { IntroView(onStart: {}, onRegister: {}) }

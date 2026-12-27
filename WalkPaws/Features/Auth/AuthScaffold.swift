import SwiftUI

/// Estructura común de las pantallas de acceso: fondo, logo, botón atrás y títulos.
struct AuthScaffold<Content: View>: View
{
    let title: String
    var description: Text?
    @ViewBuilder let content: Content
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 0)
            {
                Image("logo")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 128)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 6)
                    .padding(.bottom, 25)
                    .accessibilityHidden(true)
                
                Text(title)
                    .font(Fonts.hand(30))
                    .foregroundStyle(Colors.darkGreen)
                    .accessibilityAddTraits(.isHeader)
                
                description?
                    .font(Fonts.Manrope.medium(16))
                    .foregroundStyle(Colors.green)
                    .padding(.top, 8)
                
                content.padding(.top, 18)
            }
            .padding(.horizontal, 35)
            .padding(.bottom, 30)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
        .overlay(alignment: .topLeading) { backButton }
        .background { AuthBackground() }
    }
    
    private var backButton: some View
    {
        Button { dismiss() } label:
        {
            Image("icn_back")
                .resizable()
                .scaledToFit()
                .frame(width: 40, height: 40)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .padding(.leading, 20)
        .accessibilityLabel("Atrás")
    }
}

struct AuthBackground: View
{
    var body: some View
    {
        GeometryReader
        {
            proxy in
            Image("img_bottom")
                .resizable()
                .frame(width: proxy.size.width, height: proxy.size.height * 0.4)
                .frame(maxHeight: .infinity, alignment: .bottom)
        }
        .background(Colors.beis)
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

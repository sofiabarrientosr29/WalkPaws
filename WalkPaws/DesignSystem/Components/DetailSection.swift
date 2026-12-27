import SwiftUI

/// Título manuscrito con su contenido debajo, para las fichas.
struct DetailSection<Content: View>: View
{
    let title: String
    @ViewBuilder let content: Content
    
    var body: some View
    {
        VStack(alignment: .leading, spacing: 8)
        {
            Text(title)
                .font(Fonts.hand(20))
                .foregroundStyle(Colors.darkGreen)
                .accessibilityAddTraits(.isHeader)
            
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

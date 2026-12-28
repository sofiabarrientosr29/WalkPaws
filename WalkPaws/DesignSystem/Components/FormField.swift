import SwiftUI

/// Título pequeño encima de un campo de un formulario.
struct FormField<Content: View>: View
{
    let title: String
    @ViewBuilder let content: Content
    
    var body: some View
    {
        VStack(alignment: .leading, spacing: 6)
        {
            Text(title).font(Fonts.Manrope.bold(14)).foregroundStyle(Colors.green)
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

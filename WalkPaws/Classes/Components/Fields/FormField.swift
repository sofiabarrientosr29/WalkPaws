import SwiftUI

/// Título pequeño encima de un campo de un formulario.
struct FormField<Content: View>: View
{
  let title: LocalizedStringResource
  @ViewBuilder let content: Content
  
  var body: some View
  {
    VStack(alignment: .leading, spacing: 6)
    {
      Text(title).style(Styles.fieldLabel)
      content
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}


// MARK: - Preview
#Preview { PreviewBox { FormField(title: .day) { SketchTextArea(placeholder: .visitMessageExample, text: .constant(""), limit: 200, lines: 3...6) } } }

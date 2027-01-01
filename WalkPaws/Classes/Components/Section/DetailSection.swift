import SwiftUI

/// Título manuscrito con su contenido debajo, para las fichas.
struct DetailSection<Content: View>: View
{
  let title: LocalizedStringResource
  @ViewBuilder let content: Content
  
  var body: some View
  {
    VStack(alignment: .leading, spacing: 8)
    {
      Text(title)
        .style(Styles.card)
        .accessibilityAddTraits(.isHeader)
      
      content
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}


// MARK: - Preview
#Preview { PreviewBox { DetailSection(title: .theirDogs) { DogRow(dogs: PreviewData.dogs) { _ in } } } }

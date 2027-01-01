import SwiftUI

/// Fondo y márgenes de la app para ver un componente suelto en las previews.
struct PreviewBox<Content: View>: View
{
  @ViewBuilder let content: Content
  
  
  // MARK: - Body
  var body: some View
  {
    VStack(spacing: 20) { content }
      .padding(20)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background(Colors.beis)
      .environment(\.locale, LanguageManager.shared.locale)
      .preferredColorScheme(.light)
  }
}


// MARK: - Preview
#Preview { PreviewBox { StatValue(value: "12", title: .today) } }

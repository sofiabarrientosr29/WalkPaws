import SwiftUI

/// Dibujo con un mensaje, para pantallas vacías, errores y secciones por llegar.
struct DoodleMessage: View
{
  let image: DoodleArt.Drawing
  let title: LocalizedStringResource
  let message: LocalizedStringResource
  
  var body: some View
  {
    VStack(spacing: 6)
    {
      DoodleArt(image).frame(height: 150)
      
      Text(title)
        .style(Styles.section)
      
      Text(message)
        .style(Styles.detail1)
    }
    .multilineTextAlignment(.center)
    .padding(.horizontal, 30)
  }
}


// MARK: - Preview
#Preview { PreviewBox { DoodleMessage(image: .dogSearch, title: .weLostTheTrail, message: .checkConnection) } }

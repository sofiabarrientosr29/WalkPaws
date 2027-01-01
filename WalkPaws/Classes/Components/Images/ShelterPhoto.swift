import SwiftUI

/// Foto o portada de una cuenta, con un dibujo mientras carga o si no tiene.
struct ShelterPhoto: View
{
  let url: String?
  var placeholder = ImageResource.imgShelterPlaceholder
  
  @State private var attempt = 0
  
  var body: some View
  {
    // El color fija el tamaño; la imagen lo rellena sin deformar la tarjeta.
    Color.clear
      .overlay
      {
        AsyncImage(url: url.flatMap(URL.init(string:)))
        {
          phase in
          if let image = phase.image { image.resizable().scaledToFill() }
          else { Image(placeholder).resizable().scaledToFill().task(id: phase.error != nil) { await retry(phase.error) } }
        }
        .id(attempt)
      }
      .onChange(of: url) { attempt = 0 }
      .clipped()
      .accessibilityHidden(true)
  }
  
  /// Al volver de otra pantalla la descarga se puede cortar: se prueba otra vez.
  private func retry(_ error: Error?) async
  {
    guard error != nil, attempt < 3 else { return }
    try? await Task.sleep(for: .seconds(1))
    if !Task.isCancelled { attempt += 1 }
  }
}


// MARK: - Preview
#Preview { PreviewBox { ShelterPhoto(url: nil).frame(height: 180) } }

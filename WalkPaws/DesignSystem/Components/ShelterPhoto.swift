import SwiftUI

/// Foto del refugio, con un dibujo mientras carga o si no tiene.
struct ShelterPhoto: View
{
    let url: String?
    
    var body: some View
    {
        // El color fija el tamaño; la imagen lo rellena sin deformar la tarjeta.
        Color.clear
            .overlay
            {
                AsyncImage(url: url.flatMap(URL.init(string:)))
                {
                    image in
                    image.resizable().scaledToFill()
                }
                placeholder:
                {
                    Image("img_shelter_placeholder").resizable().scaledToFill()
                }
            }
            .clipped()
            .accessibilityHidden(true)
    }
}

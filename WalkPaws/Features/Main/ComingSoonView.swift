import SwiftUI

/// Marcador para las secciones que todavía no existen.
struct ComingSoonView: View
{
    let title: String
    
    var body: some View
    {
        DoodleMessage(image: "art_dog_walk", title: title, message: "Estamos preparando esta sección. ¡Muy pronto!")
    }
}

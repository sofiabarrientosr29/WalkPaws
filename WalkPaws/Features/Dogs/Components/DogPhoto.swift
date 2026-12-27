import SwiftUI

/// Foto del perro. Si no tiene, un dibujo con su color de pelo.
struct DogPhoto: View
{
    static let drawings = 3
    
    let dog: Dog
    var index = 0
    
    /// Páginas de la galería: sus fotos o, si no tiene, los dibujos.
    static func count(_ dog: Dog) -> Int
    {
        dog.photo_urls.isEmpty ? drawings : dog.photo_urls.count
    }
    
    private var background: Color
    {
        switch dog.coat
        {
        case .golden: Colors.leaf
        case .brown: Colors.softYellow
        case .black: Colors.softOrange
        case .white: Colors.leaf
        case .grey: Colors.softYellow
        }
    }
    
    var body: some View
    {
        background
            .overlay
            {
                if dog.photo_urls.indices.contains(index)
                {
                    AsyncImage(url: URL(string: dog.photo_urls[index]))
                    {
                        image in
                        image.resizable().scaledToFill()
                    }
                    placeholder: { drawing }
                }
                else { drawing }
            }
            .clipped()
            .accessibilityHidden(true)
    }
    
    private var drawing: some View
    {
        Image("dog_\(dog.coat.rawValue)_\(index % Self.drawings + 1)")
            .resizable()
            .scaledToFit()
            .padding(12)
    }
}

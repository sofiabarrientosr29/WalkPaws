import SwiftUI

/// Fotos del perro. Si caben más, un botón para añadirlas.
struct ManagedDogPhotos: View
{
  let dog: Dog
  let onAdd: () -> Void
  
  var body: some View
  {
    let photos = dog.photoUrls.compactMap(URL.init(string:)).map { LargePhoto.url($0) }
    
    return DetailSection(title: .dogPhotos)
    {
      ScrollView(.horizontal, showsIndicators: false)
      {
        HStack(spacing: 12)
        {
          ForEach(dog.photoUrls.indices, id: \.self)
          {
            DogPhoto(dog: dog, index: $0)
              .frame(width: 104, height: 104)
              .clipShape(SketchShape(radius: 18, seed: 9))
              .overlay { SketchShape(radius: 18, seed: 9).stroke(Colors.darkGreen, lineWidth: 1.8) }
              .opensPhotos(photos, at: $0)
          }
          
          if dog.photoUrls.count < Constants.maxDogPhotos { addButton }
        }
        .padding(4)
      }
      .scrollClipDisabled()
    }
  }
  
  private var addButton: some View
  {
    Button(action: onAdd)
    {
      VStack(spacing: 6)
      {
        Image(.icnCamera).iconSize(28).foregroundStyle(Colors.darkGreen)
        Text(.addPhotos).style(Styles.tag).multilineTextAlignment(.center)
      }
      .frame(width: 104, height: 104)
      .sketchCard(fill: Colors.softYellow, seed: 17)
      .contentShape(.rect)
    }
    .buttonStyle(.plain)
  }
}


// MARK: - Preview
#Preview { PreviewBox { ManagedDogPhotos(dog: PreviewData.dog) {} } }

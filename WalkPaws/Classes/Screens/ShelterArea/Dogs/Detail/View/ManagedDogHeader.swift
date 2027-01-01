import SwiftUI

struct ManagedDogHeader: View
{
  let dog: Dog
  
  var body: some View
  {
    HStack(spacing: 16)
    {
      DogPortrait(dog: dog, size: 104).opensPhotos(dog.photoUrls.compactMap(URL.init(string:)).map { .url($0) })
      
      VStack(alignment: .leading, spacing: 4)
      {
        Text(dog.name).style(Styles.title2).accessibilityAddTraits(.isHeader)
        Text(dog.breed).style(Styles.text2)
        Text(dog.lastWalkText).style(Styles.detail3)
        
        Text(dog.needText)
          .style(Styles.tag)
          .padding(.horizontal, 11)
          .padding(.vertical, 4)
          .background(dog.needsWalk ? Colors.yellow : Colors.leaf, in: .capsule)
      }
    }
  }
}


// MARK: - Preview
#Preview { PreviewBox { ManagedDogHeader(dog: PreviewData.dog) } }

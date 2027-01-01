import SwiftUI

/// Tarjetas de perros en dos columnas.
struct DogGrid: View
{
  let dogs: [Dog]
  let onDog: (Dog) -> Void
  
  var body: some View
  {
    LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible())], spacing: 14)
    {
      ForEach(dogs)
      {
        dog in
        Button { onDog(dog) } label: { DogCard(dog: dog) }
          .buttonStyle(.plain)
      }
    }
  }
}


// MARK: - Preview
#Preview { PreviewBox { DogGrid(dogs: PreviewData.dogs) { _ in } } }

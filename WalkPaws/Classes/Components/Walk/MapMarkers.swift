import CoreLocation
import SwiftUI

struct ShelterPin: View
{
  var body: some View
  {
    Image(.icoHome)
      .resizable()
      .scaledToFit()
      .padding(7)
      .frame(width: 42, height: 42)
      .background(Colors.darkGreen, in: .circle)
      .overlay { Circle().stroke(Colors.beis, lineWidth: 2.5) }
  }
}

/// Tu posición durante el paseo: el perro que te acompaña.
struct DogMarker: View
{
  let dog: Dog
  
  var body: some View
  {
    DogPhoto(dog: dog, drawingPadding: 7)
      .frame(width: 60, height: 60)
      .clipShape(.circle)
      .overlay { Circle().stroke(Colors.orange, lineWidth: 3.5) }
      .accessibilityElement()
      .accessibilityLabel(.youAnd(dog.name))
  }
}


// MARK: - Preview
#Preview
{
  PreviewBox
  {
    ShelterPin()
    DogMarker(dog: PreviewData.dog)
  }
}

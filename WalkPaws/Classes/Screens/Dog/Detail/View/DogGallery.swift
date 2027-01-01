import SwiftUI

struct DogGallery: View
{
  @ObservedObject var state: DogDetailState
  
  var body: some View
  {
    TabView(selection: $state.page)
    {
      ForEach(0..<DogPhoto.count(state.dog), id: \.self) { DogPhoto(dog: state.dog, index: $0).tag($0) }
    }
    .opensPhotos(state.dog.photoUrls.compactMap(URL.init(string:)).map { .url($0) }, at: state.page)
    .tabViewStyle(.page(indexDisplayMode: .never))
    .frame(height: 280)
    .clipShape(SketchShape(radius: 22, seed: 14))
    .overlay { SketchShape(radius: 22, seed: 14).stroke(Colors.darkGreen, lineWidth: 2) }
    .overlay(alignment: .bottom)
    {
      HStack(spacing: 7)
      {
        ForEach(0..<DogPhoto.count(state.dog), id: \.self)
        {
          Circle()
            .fill($0 == state.page ? Colors.darkGreen : Colors.beis)
            .stroke(Colors.darkGreen, lineWidth: 1.2)
            .frame(width: 9, height: 9)
        }
      }
      .padding(.bottom, 14)
      .opacity(DogPhoto.count(state.dog) > 1 ? 1 : 0)
      .accessibilityHidden(true)
    }
  }
}


// MARK: - Preview
#Preview { PreviewBox { DogGallery(state: PreviewData.dogDetail) } }

import PhotosUI
import SwiftUI

/// Foto o portada que se cambia al tocarla.
struct CoverPhotoField: View
{
  let url: String?
  var placeholder = ImageResource.imgShelterPlaceholder
  let height: CGFloat
  @Binding var data: Data?
  let onError: () -> Void
  
  @State private var item: PhotosPickerItem?
  @State private var isLoading = false
  
  var body: some View
  {
    PhotosPicker(selection: $item, matching: .images)
    {
      Color.clear
        .frame(height: height)
        .overlay
        {
          if let data, let image = UIImage(data: data) { Image(uiImage: image).resizable().scaledToFill() }
          else { ShelterPhoto(url: url, placeholder: placeholder) }
        }
        .clipShape(SketchShape(radius: 20, seed: 11))
        .overlay { SketchShape(radius: 20, seed: 11).stroke(Colors.darkGreen, lineWidth: 1.8) }
        .overlay(alignment: .bottomTrailing)
        {
          Group
          {
            if isLoading { ProgressView().tint(Colors.darkGreen) }
            else { Image(.icnCamera).iconSize(20).foregroundStyle(Colors.darkGreen) }
          }
          .frame(width: 38, height: 38)
          .background(Colors.yellow, in: .circle)
          .padding(8)
        }
        .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .accessibilityLabel(.changePhoto)
    .task(id: item)
    {
      guard let item else { return }
      isLoading = true
      defer { isLoading = false }
      
      let raw = try? await item.loadTransferable(type: Data.self)
      guard !Task.isCancelled else { return }
      
      if let raw, let jpeg = ImageResizer.jpeg(from: raw, maxSize: 1600) { data = jpeg }
      else { onError() }
    }
  }
}


// MARK: - Preview
#Preview { PreviewBox { CoverPhotoField(url: nil, height: 180, data: .constant(nil)) {} } }

import SwiftUI

/// Foto del chat en grande.
struct ChatPhotoScreen: View
{
  let url: URL
  
  
  // MARK: - Body
  var body: some View
  {
    AsyncImage(url: url) { $0.resizable().scaledToFit() } placeholder: { ProgressView().tint(Colors.darkGreen) }
      .accessibilityLabel(.photo)
      .detailScreen()
  }
}


// MARK: - Preview
#Preview { ChatPhotoScreen(url: PreviewData.photoURL) }

import SwiftUI

/// Foto del chat en grande.
struct ChatPhotoScreen: View
{
  let url: URL
  
  
  // MARK: - Body
  var body: some View
  {
    PhotoViewer(photos: [.url(url)], page: 0).toolbar(.hidden, for: .navigationBar)
  }
}


// MARK: - Preview
#Preview { ChatPhotoScreen(url: PreviewData.photoURL) }

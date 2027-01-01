import SwiftUI

/// Fotos y vídeos que se pasan deslizando. Si hay varias, asoma la siguiente y unos puntos marcan por cuál va.
struct PhotoCarousel: View
{
  let urls: [URL]
  let height: CGFloat
  /// Los puntos van encima de la foto, para que ocupe menos.
  var isCompact = false
  /// Al tocar una foto se ve en grande.
  var opensPhotos = false
  
  @State private var page: Int?
  
  var body: some View
  {
    VStack(spacing: 10)
    {
      ScrollView(.horizontal, showsIndicators: false)
      {
        HStack(spacing: 10)
        {
          ForEach(Array(urls.enumerated()), id: \.offset)
          {
            index, url in
            slide(url, index)
              .frame(height: height)
              .clipShape(SketchShape(radius: 20, seed: 14))
              .overlay { SketchShape(radius: 20, seed: 14).stroke(Colors.darkGreen, lineWidth: 1.8).padding(1) }
              .containerRelativeFrame(.horizontal) { width, _ in urls.count > 1 ? width - 34 : width }
          }
        }
        .scrollTargetLayout()
      }
      .scrollTargetBehavior(.viewAligned)
      .scrollPosition(id: $page)
      .scrollDisabled(urls.count < 2)
      
      if urls.count > 1, !isCompact { dots }
    }
    .overlay(alignment: .bottom)
    {
      if urls.count > 1, isCompact
      {
        dots
          .padding(6)
          .background(Colors.beis.opacity(0.85), in: .capsule)
          .padding(.bottom, 8)
          .allowsHitTesting(false)
      }
    }
  }
  
  /// Sin los vídeos, que ya tienen su propio reproductor.
  private var photos: [URL] { urls.filter { $0.pathExtension != "mp4" } }
  
  private var dots: some View
  {
    HStack(spacing: 6)
    {
      ForEach(urls.indices, id: \.self)
      {
        let isCurrent = $0 == (page ?? 0)
        Capsule().fill(isCurrent ? Colors.orange : Colors.lightGreenFooter.opacity(0.5)).frame(width: isCurrent ? 18 : 7, height: 7)
      }
    }
    .animation(.snappy, value: page)
    .accessibilityHidden(true)
  }
  
  @ViewBuilder
  private func slide(_ url: URL, _ index: Int) -> some View
  {
    if url.pathExtension == "mp4" { PostVideo(url: url) }
    else
    {
      // Al recortar tanto se quita más de abajo que de arriba, que es donde suele estar la cara.
      Colors.superLightGreen
        .overlay(alignment: .top)
        {
          AsyncImage(url: url) { $0.resizable().scaledToFill() } placeholder: { ProgressView().tint(Colors.darkGreen) }
            .alignmentGuide(.top) { ($0.height - height) / (isCompact ? 6 : 2) }
        }
        .accessibilityElement()
        .accessibilityLabel(.photoPosition(index + 1, urls.count))
        .opensPhotos(opensPhotos ? photos.map { .url($0) } : [], at: photos.firstIndex(of: url) ?? 0)
    }
  }
}


// MARK: - Preview
#Preview
{
  PreviewBox
  {
    PhotoCarousel(urls: PreviewData.photoURLs, height: 290)
    PhotoCarousel(urls: PreviewData.photoURLs, height: 170, isCompact: true)
  }
}

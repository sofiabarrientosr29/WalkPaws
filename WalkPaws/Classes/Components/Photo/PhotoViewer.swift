import SwiftUI

/// Foto que se puede ver en grande: de internet o ya cargada.
enum LargePhoto: Hashable
{
  case url(URL)
  case image(UIImage)
}

/// Fotos a pantalla completa. Se amplían pellizcando o con dos toques, y se pasan deslizando.
struct PhotoViewer: View
{
  let photos: [LargePhoto]
  @State var page: Int
  
  @Environment(\.dismiss) private var dismiss
  
  var body: some View
  {
    TabView(selection: $page)
    {
      ForEach(Array(photos.enumerated()), id: \.offset) { index, photo in LargePhotoPage(photo: photo, position: index + 1, total: photos.count).tag(index) }
    }
    .tabViewStyle(.page(indexDisplayMode: .never))
    .ignoresSafeArea()
    .background { Color.black.ignoresSafeArea() }
    .overlay(alignment: .topTrailing)
    {
      Button { dismiss() } label: { CircleIcon(icon: .icnClose) }
        .buttonStyle(.plain)
        .accessibilityLabel(.back)
        .padding(.horizontal, 20)
        .padding(.top, 6)
    }
    .overlay(alignment: .bottom)
    {
      if photos.count > 1
      {
        Text(verbatim: "\(page + 1) / \(photos.count)")
          .style(Styles.message)
          .padding(.horizontal, 14)
          .frame(height: 32)
          .background(Colors.beis.opacity(0.9), in: .capsule)
          .padding(.bottom, 10)
          .accessibilityHidden(true)
      }
    }
    .accessibilityAction(.escape) { dismiss() }
  }
}

private struct LargePhotoPage: View
{
  let photo: LargePhoto
  let position: Int
  let total: Int
  
  @State private var image: UIImage?
  @State private var hasError = false
  
  var body: some View
  {
    Group
    {
      if let image
      {
        ZoomableImage(image: image)
          .accessibilityElement()
          .accessibilityLabel(.photoPosition(position, total))
          .accessibilityAddTraits(.isImage)
      }
      else if hasError { Text(.photoUnavailable).style(Styles.text1.color(Colors.beis)) }
      else { ProgressView().tint(Colors.beis) }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .task
    {
      switch photo
      {
      case .image(let loaded): image = loaded
      case .url(let url):
        let data = try? await URLSession.shared.data(from: url).0
        guard !Task.isCancelled else { return }
        image = data.flatMap(UIImage.init(data:))
        hasError = image == nil
      }
    }
  }
}

/// Imagen con el zoom de iOS.
private struct ZoomableImage: UIViewRepresentable
{
  let image: UIImage
  
  func makeUIView(context: Context) -> ZoomScrollView { ZoomScrollView(image: image) }
  func updateUIView(_ view: ZoomScrollView, context: Context) {}
}

private final class ZoomScrollView: UIScrollView, UIScrollViewDelegate
{
  private let imageView: UIImageView
  private var lastSize = CGSize.zero
  
  
  // MARK: - Init
  init(image: UIImage)
  {
    imageView = UIImageView(image: image)
    super.init(frame: .zero)
    
    imageView.contentMode = .scaleAspectFit
    addSubview(imageView)
    
    delegate = self
    maximumZoomScale = 5
    showsHorizontalScrollIndicator = false
    showsVerticalScrollIndicator = false
    contentInsetAdjustmentBehavior = .never
    
    let doubleTap = UITapGestureRecognizer(target: self, action: #selector(toggleZoom))
    doubleTap.numberOfTapsRequired = 2
    addGestureRecognizer(doubleTap)
  }
  
  required init?(coder: NSCoder)
  {
    nil
  }
  
  
  // MARK: - Layout
  override func layoutSubviews()
  {
    super.layoutSubviews()
    
    guard bounds.size != lastSize, let size = imageView.image?.size, size.width > 0, size.height > 0 else { return }
    lastSize = bounds.size
    zoomScale = 1
    
    let scale = min(bounds.width / size.width, bounds.height / size.height)
    imageView.frame = CGRect(x: 0, y: 0, width: size.width * scale, height: size.height * scale)
    contentSize = imageView.frame.size
    center()
  }
  
  /// La foto se queda en medio cuando ocupa menos que la pantalla.
  private func center()
  {
    let x = max(0, (bounds.width - contentSize.width) / 2), y = max(0, (bounds.height - contentSize.height) / 2)
    contentInset = UIEdgeInsets(top: y, left: x, bottom: y, right: x)
  }
  
  
  // MARK: - Zoom
  func viewForZooming(in scrollView: UIScrollView) -> UIView? { imageView }
  
  func scrollViewDidZoom(_ scrollView: UIScrollView)
  {
    center()
  }
  
  @objc private func toggleZoom(_ gesture: UITapGestureRecognizer)
  {
    guard zoomScale <= 1 else { return setZoomScale(1, animated: true) }
    
    let point = gesture.location(in: imageView), width = bounds.width / 2.5, height = bounds.height / 2.5
    zoom(to: CGRect(x: point.x - width / 2, y: point.y - height / 2, width: width, height: height), animated: true)
  }
}

extension View
{
  /// Al tocar, abre las fotos en grande empezando por `index`. Sin fotos no hace nada.
  func opensPhotos(_ photos: [LargePhoto], at index: Int = 0) -> some View
  {
    modifier(PhotoOpener(photos: photos, index: index))
  }
}

private struct PhotoOpener: ViewModifier
{
  let photos: [LargePhoto]
  let index: Int
  
  @State private var isOpen = false
  
  func body(content: Content) -> some View
  {
    if photos.isEmpty { content }
    else
    {
      content
        .contentShape(.rect)
        .onTapGesture { isOpen = true }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(.viewLarger)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { isOpen = true }
        .fullScreenCover(isPresented: $isOpen) { PhotoViewer(photos: photos, page: min(index, photos.count - 1)) }
    }
  }
}


// MARK: - Preview
#Preview { PhotoViewer(photos: PreviewData.photoURLs.map { .url($0) }, page: 0) }

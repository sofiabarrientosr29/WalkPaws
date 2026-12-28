import SwiftUI

/// Fotos que se pasan deslizando. Si hay varias, asoma la siguiente y unos puntos marcan por cuál va.
struct PhotoCarousel: View
{
    let urls: [URL]
    let height: CGFloat
    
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
                        photo(url)
                            .containerRelativeFrame(.horizontal) { width, _ in urls.count > 1 ? width - 34 : width }
                            .accessibilityElement()
                            .accessibilityLabel("Foto \(index + 1) de \(urls.count)")
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $page)
            .scrollDisabled(urls.count < 2)
            
            if urls.count > 1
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
        }
    }
    
    private func photo(_ url: URL) -> some View
    {
        Colors.superLightGreen
            .overlay { AsyncImage(url: url) { $0.resizable().scaledToFill() } placeholder: { ProgressView().tint(Colors.darkGreen) } }
            .frame(height: height)
            .clipShape(SketchShape(radius: 20, seed: 14))
            .overlay { SketchShape(radius: 20, seed: 14).stroke(Colors.darkGreen, lineWidth: 1.8).padding(1) }
    }
}

import ImageIO
import UIKit

nonisolated enum ImageResizer
{
    /// Reduce la foto y la convierte a JPEG. También elimina datos ocultos como la ubicación.
    static func jpeg(from data: Data, maxSize: Int = 800) -> Data?
    {
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxSize
        ]
        
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
        else { return nil }
        
        return UIImage(cgImage: image).jpegData(compressionQuality: 0.8)
    }
}

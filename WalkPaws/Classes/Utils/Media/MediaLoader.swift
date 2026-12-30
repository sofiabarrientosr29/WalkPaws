import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

/// Prepara para subir una foto o un vídeo elegidos en la galería.
enum MediaLoader
{
    static func load(_ item: PhotosPickerItem) async -> PostMedia?
    {
        if item.isVideo
        {
            guard let video = try? await item.loadTransferable(type: PickedVideo.self) else { return nil }
            defer { try? FileManager.default.removeItem(at: video.url) }
            return try? await VideoCompressor.media(from: video.url)
        }
        
        guard let data = try? await item.loadTransferable(type: Data.self),
              let jpeg = await Task.detached(operation: { ImageResizer.jpeg(from: data, maxSize: 1600) }).value,
              let image = UIImage(data: jpeg)
        else { return nil }
        
        return PostMedia(kind: .photo, data: jpeg, preview: image)
    }
}

extension PhotosPickerItem
{
    /// Las Live Photos llevan un vídeo dentro, pero cuentan como foto.
    var isVideo: Bool
    {
        supportedContentTypes.contains { $0.conforms(to: .movie) } && !supportedContentTypes.contains { $0.conforms(to: .image) }
    }
}

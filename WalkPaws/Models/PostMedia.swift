import UIKit

/// Foto o vídeo preparado para subirse con una publicación.
nonisolated struct PostMedia: Identifiable
{
    enum Kind { case photo, video }
    
    let id = UUID()
    let kind: Kind
    let data: Data
    let preview: UIImage
    
    var fileExtension: String { kind == .video ? "mp4" : "jpg" }
    var contentType: String { kind == .video ? "video/mp4" : "image/jpeg" }
}

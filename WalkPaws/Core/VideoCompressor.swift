import AVFoundation
import CoreTransferable
import UIKit

/// Vídeo elegido en la galería, copiado a un archivo temporal.
nonisolated struct PickedVideo: Transferable
{
    let url: URL
    
    static var transferRepresentation: some TransferRepresentation
    {
        FileRepresentation(importedContentType: .movie)
        {
            received in
            let copy = VideoCompressor.temporaryURL(received.file.pathExtension)
            try FileManager.default.copyItem(at: received.file, to: copy)
            return PickedVideo(url: copy)
        }
    }
}

nonisolated enum VideoCompressor
{
    static let maxSeconds = 30
    
    /// El mismo límite que tiene Supabase para cada archivo.
    private static let maxBytes = 25 * 1024 * 1024
    
    enum Failure: Error { case tooBig, unreadable }
    
    /// Recorta a los primeros segundos y reduce el vídeo. También elimina datos ocultos como la ubicación.
    static func media(from url: URL) async throws -> PostMedia
    {
        let asset = AVURLAsset(url: url)
        let duration = try await asset.load(.duration)
        let range = CMTimeRange(start: .zero, duration: min(duration, CMTime(seconds: Double(maxSeconds), preferredTimescale: 600)))
        
        for preset in [AVAssetExportPreset960x540, AVAssetExportPresetMediumQuality]
        {
            guard let session = AVAssetExportSession(asset: asset, presetName: preset) else { throw Failure.unreadable }
            
            let output = temporaryURL("mp4")
            defer { try? FileManager.default.removeItem(at: output) }
            
            session.timeRange = range
            session.shouldOptimizeForNetworkUse = true
            session.metadataItemFilter = .forSharing()
            try await session.export(to: output, as: .mp4)
            
            let data = try Data(contentsOf: output)
            if data.count <= maxBytes { return PostMedia(kind: .video, data: data, preview: try await frame(of: output)) }
        }
        
        throw Failure.tooBig
    }
    
    /// Primera imagen del vídeo.
    static func frame(of url: URL) async throws -> UIImage
    {
        let generator = AVAssetImageGenerator(asset: AVURLAsset(url: url))
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 1080, height: 1080)
        return UIImage(cgImage: try await generator.image(at: .zero).image)
    }
    
    static func temporaryURL(_ fileExtension: String) -> URL
    {
        FileManager.default.temporaryDirectory.appending(path: UUID().uuidString).appendingPathExtension(fileExtension)
    }
}

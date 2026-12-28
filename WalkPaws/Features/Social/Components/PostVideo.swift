import AVKit
import Combine
import SwiftUI

/// Vídeo de una publicación. Enseña la primera imagen y se reproduce al tocarlo.
struct PostVideo: View
{
    let url: URL
    
    @State private var player: AVPlayer?
    @State private var poster: UIImage?
    
    /// El enlace caduca y cambia, pero la ruta del archivo no.
    private static let posters = NSCache<NSString, UIImage>()
    
    var body: some View
    {
        Colors.superLightGreen
            .overlay
            {
                if let player { VideoPlayer(player: player) }
                else { cover }
            }
            .task(id: url.path()) { await loadPoster() }
            .onReceive(NotificationCenter.default.publisher(for: AVPlayerItem.didPlayToEndTimeNotification).receive(on: DispatchQueue.main))
            {
                if let item = player?.currentItem, $0.object as? AVPlayerItem === item { stop() }
            }
            .onScrollVisibilityChange(threshold: 0.3) { if !$0 { stop() } }
            .onDisappear(perform: stop)
    }
    
    private var cover: some View
    {
        Button(action: play)
        {
            Color.clear
                .overlay { if let poster { Image(uiImage: poster).resizable().scaledToFill() } }
                .clipped()
                .overlay
                {
                    Image(systemName: "play.fill")
                        .font(.system(size: 24))
                        .foregroundStyle(Colors.beis)
                        .frame(width: 64, height: 64)
                        .background(Colors.darkGreen.opacity(0.85), in: .circle)
                }
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Reproducir vídeo")
    }
    
    private func play()
    {
        // Suena aunque el móvil esté en silencio, porque la persona ha pedido verlo.
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
        player = AVPlayer(url: url)
        player?.play()
    }
    
    private func stop()
    {
        guard player != nil else { return }
        player?.pause()
        player = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
    
    private func loadPoster() async
    {
        let key = url.path() as NSString
        poster = Self.posters.object(forKey: key)
        guard poster == nil, let image = try? await VideoCompressor.frame(of: url) else { return }
        
        Self.posters.setObject(image, forKey: key)
        poster = image
    }
}

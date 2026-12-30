import SwiftUI

/// Los mensajes propios van a la derecha, en verde, con uno o dos checks: enviado o visto.
struct ChatBubble: View
{
    let message: ChatMessage
    let isMine: Bool
    var mediaURL: URL?
    var onPhoto: (URL) -> Void = { _ in }
    
    var body: some View
    {
        VStack(alignment: .trailing, spacing: 4)
        {
            if message.mediaPath != nil { media }
            
            if !message.body.isEmpty
            {
                Text(message.body)
                    .font(Fonts.Manrope.medium(15))
                    .foregroundStyle(isMine ? Colors.beis : Colors.darkGreen)
                    .textSelection(.enabled)
            }
            
            HStack(spacing: 4)
            {
                Text(message.createdAt.hourText)
                    .font(Fonts.Manrope.regular(11))
                    .foregroundStyle(isMine ? Colors.leaf : Colors.gray)
                
                if isMine
                {
                    Image(message.readAt == nil ? .icnCheck : .icnCheckDouble)
                        .iconSize(15)
                        .foregroundStyle(message.readAt == nil ? Colors.leaf : Colors.yellow)
                        .accessibilityLabel(message.readAt == nil ? .messageSent : .messageSeen)
                }
            }
        }
        .padding(.horizontal, message.mediaPath == nil ? 14 : 8)
        .padding(.vertical, message.mediaPath == nil ? 9 : 8)
        .sketchCard(fill: isMine ? Colors.darkGreen : .white, lineWidth: 1.4, seed: UInt64(message.body.count + 5), offset: 0)
        .frame(maxWidth: 290, alignment: isMine ? .trailing : .leading)
        .frame(maxWidth: .infinity, alignment: isMine ? .trailing : .leading)
    }
    
    private var media: some View
    {
        Colors.superLightGreen
            .overlay
            {
                if let mediaURL
                {
                    if mediaURL.pathExtension == "mp4" { PostVideo(url: mediaURL) }
                    else
                    {
                        Button { onPhoto(mediaURL) } label:
                        {
                            Color.clear
                                .overlay { AsyncImage(url: mediaURL) { $0.resizable().scaledToFill() } placeholder: { ProgressView().tint(Colors.darkGreen) } }
                                .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(.photo)
                    }
                }
            }
            .frame(width: 220, height: 260)
            .clipShape(SketchShape(radius: 16, seed: 5))
    }
}

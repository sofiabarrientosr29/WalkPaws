import SwiftUI

/// Foto, nombre y fecha de una publicación. Al tocarlo se abre el perfil.
struct PostAuthor: View
{
    let author: Author?
    let avatarURL: URL?
    let date: Date
    var size: CGFloat = 46
    let action: (() -> Void)?
    
    private var name: String { author?.name ?? tr("Usuario de WalkPaws") }
    
    var body: some View
    {
        Button { action?() } label:
        {
            HStack(spacing: 10)
            {
                UserAvatar(name: name, url: avatarURL, size: size)
                
                VStack(alignment: .leading, spacing: 0)
                {
                    HStack(spacing: 6)
                    {
                        Text(name).font(Fonts.hand(17)).foregroundStyle(Colors.darkGreen).lineLimit(1)
                        
                        if author?.isShelter == true
                        {
                            Text("Refugio")
                                .font(Fonts.Manrope.bold(11))
                                .foregroundStyle(Colors.beis)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(Colors.darkGreen, in: .capsule)
                                .fixedSize()
                        }
                    }
                    
                    Text(date, format: .relative(presentation: .named))
                        .font(Fonts.Manrope.regular(12))
                        .foregroundStyle(Colors.gray)
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .allowsHitTesting(action != nil && author != nil)
        .accessibilityElement(children: .combine)
    }
}

import SwiftUI

/// Foto, nombre y fecha de una publicación. Al tocarlo se abre el perfil.
struct PostAuthor: View
{
  let author: Author?
  let avatarURL: URL?
  let date: Date
  var size: CGFloat = 46
  let action: (() -> Void)?
  
  private var name: String { author?.name ?? tr(.walkpawsUser) }
  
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
            Text(name).style(Styles.cellTitleSmall).lineLimit(1)
            
            if author?.isShelter == true
            {
              Text(.shelter)
                .style(Styles.tag.size(11).color(Colors.beis))
                .padding(.horizontal, 8)
                .padding(.vertical, 2)
                .background(Colors.darkGreen, in: .capsule)
                .fixedSize()
            }
          }
          
          Text(date, format: .relative(presentation: .named))
            .style(Styles.date)
        }
      }
      .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .allowsHitTesting(action != nil && author != nil)
    .accessibilityElement(children: .combine)
  }
}


// MARK: - Preview
#Preview
{
  PreviewBox
  {
    PostAuthor(author: .user(PreviewData.person), avatarURL: PreviewData.avatarURL, date: PreviewData.daysAgo(1), action: nil)
    PostAuthor(author: .shelter(PreviewData.shelter), avatarURL: nil, date: PreviewData.daysAgo(3), action: nil)
  }
}

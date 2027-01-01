import SwiftUI

struct ContainerHeader: View
{
  let isShelter: Bool
  let showsLine: Bool
  let onCalendar: () -> Void
  let onMessages: () -> Void
  let onNotices: () -> Void
  
  var body: some View
  {
    HStack(spacing: 8)
    {
      DogLogo().frame(width: 48).padding(.vertical, 5)
      
      Text(verbatim: "WalkPaws")
        .style(Styles.section.size(21))
      
      Spacer()
      
      HStack(spacing: 2)
      {
        // El paseador abre su calendario; el refugio, su agenda de paseos.
        HeaderButton(icon: .icnCalendar, title: isShelter ? .walkPlanner : .calendar, action: onCalendar)
        HeaderButton(icon: MessageManager.shared.unread > 0 ? .icnCommentFill : .icnComment, title: .messages, count: MessageManager.shared.unread, action: onMessages)
        HeaderButton(icon: NoticeManager.shared.unread.isEmpty ? .icnBell : .icnBellFill, title: .notifications, count: NoticeManager.shared.unread.count, action: onNotices)
      }
    }
    .padding(.horizontal, 14)
    .padding(.bottom, 6)
    .overlay(alignment: .bottom)
    {
      Colors.leaf
        .frame(height: 1)
        .opacity(showsLine ? 1 : 0)
    }
  }
}


// MARK: - Preview
#Preview { PreviewBox { ContainerHeader(isShelter: false, showsLine: true, onCalendar: {}, onMessages: {}, onNotices: {}) } }

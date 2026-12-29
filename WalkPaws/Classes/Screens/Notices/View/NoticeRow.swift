import SwiftUI

struct NoticeRow: View
{
    let notice: AppNotice
    let isNew: Bool
    let onOpen: () -> Void
    
    var body: some View
    {
        Button(action: onOpen)
        {
            HStack(alignment: .top, spacing: 12)
            {
                Image(systemName: notice.icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Colors.orange)
                    .frame(width: 42, height: 42)
                    .background(isNew ? .white : notice.fill, in: .circle)
                
                VStack(alignment: .leading, spacing: 2)
                {
                    Text(notice.title).style(Styles.cellTitleSmall)
                    Text(notice.detail).style(Styles.text3).lineLimit(2)
                    
                    if let date = notice.date
                    {
                        Text(date.formatted(.relative(presentation: .named).locale(LanguageManager.shared.locale))).style(Styles.date)
                    }
                }
                .multilineTextAlignment(.leading)
                
                Spacer(minLength: 0)
                if isNew { Circle().fill(Colors.orange).frame(width: 9, height: 9).padding(.top, 6).accessibilityLabel(.unread) }
            }
            .padding(14)
            .sketchCard(fill: isNew ? notice.fill : .white, seed: UInt64(notice.title.key.count + 8))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
}

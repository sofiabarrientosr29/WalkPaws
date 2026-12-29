import SwiftUI

/// Campana de la cabecera, con los avisos sin leer.
struct NoticeBell: View
{
    let action: () -> Void
    
    var body: some View
    {
        let count = NoticeManager.shared.unread.count
        
        Button(action: action)
        {
            Image(systemName: count > 0 ? "bell.fill" : "bell")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Colors.darkGreen)
                .symbolEffect(.bounce, value: count)
                .frame(width: 44, height: 44)
                .overlay(alignment: .topTrailing)
                {
                    if count > 0
                    {
                        Text(verbatim: count > 9 ? "9+" : "\(count)")
                            .font(Fonts.Manrope.bold(11))
                            .foregroundStyle(Colors.darkGreen)
                            .padding(.horizontal, 5)
                            .frame(minWidth: 19, minHeight: 19)
                            .background(Colors.yellow, in: .capsule)
                            .overlay { Capsule().stroke(Colors.darkGreen, lineWidth: 1.4) }
                            .offset(x: 1, y: 2)
                    }
                }
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(.notifications)
        .accessibilityValue(count > 0 ? .unreadCount(count) : "")
    }
}

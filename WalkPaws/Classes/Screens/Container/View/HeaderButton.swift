import SwiftUI

/// Botón de la cabecera. Avisa de lo que queda sin leer.
struct HeaderButton: View
{
  let icon: ImageResource
  let title: LocalizedStringResource
  var count = 0
  let action: () -> Void
  
  var body: some View
  {
    Button(action: action)
    {
      Image(icon)
        .iconSize(26)
        .foregroundStyle(Colors.darkGreen)
        .bounce(count)
        .frame(width: 44, height: 44)
        .overlay(alignment: .topTrailing) { if count > 0 { CountBadge(count: count).offset(x: 1, y: 2) } }
        .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .accessibilityLabel(title)
    .accessibilityValue(count > 0 ? .unreadCount(count) : "")
  }
}


// MARK: - Preview
#Preview
{
  PreviewBox
  {
    HeaderButton(icon: .icnCalendar, title: .calendar) {}
    HeaderButton(icon: .icnComment, title: .messages, count: 3) {}
  }
}

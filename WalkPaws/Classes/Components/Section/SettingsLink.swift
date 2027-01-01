import SwiftUI

/// Ajuste que abre otra pantalla.
struct SettingsLink: View
{
  let title: LocalizedStringResource
  let action: () -> Void
  
  var body: some View
  {
    Button(action: action)
    {
      HStack
      {
        Text(title).style(Styles.value)
        Spacer()
        Image(.icnChevronRight).iconSize(18).foregroundStyle(Colors.green).accessibilityHidden(true)
      }
      .frame(minHeight: 36)
      .contentShape(.rect)
    }
    .buttonStyle(.plain)
  }
}


// MARK: - Preview
#Preview { PreviewBox { SettingsLink(title: .blockedAccounts) {} } }

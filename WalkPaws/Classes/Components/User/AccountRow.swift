import SwiftUI

/// Una cuenta en una lista. Los refugios van en verde.
struct AccountRow: View
{
  let account: Account
  
  var body: some View
  {
    HStack(spacing: 12)
    {
      UserAvatar(name: account.name, url: account.avatarURL, size: 50)
      
      VStack(alignment: .leading, spacing: 0)
      {
        Text(account.name).style(Styles.cellTitle)
        
        if account.isShelter { Text(.text([tr(.shelter), account.city].compactMap(\.self).joined(separator: " · "))).style(Styles.detail3) }
        else if let city = account.city { Text(city).style(Styles.detail3) }
      }
      .lineLimit(1)
      
      Spacer(minLength: 0)
      Image(.icnChevronRight).iconSize(18).foregroundStyle(Colors.green)
    }
    .padding(12)
    .sketchCard(fill: account.isShelter ? Colors.leaf : .white, seed: UInt64(account.name.count + 20))
    .contentShape(.rect)
    .accessibilityElement(children: .combine)
  }
}


// MARK: - Preview
#Preview
{
  PreviewBox
  {
    AccountRow(account: PreviewData.account)
    AccountRow(account: .shelter(PreviewData.shelter))
  }
}

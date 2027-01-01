import SwiftUI

struct LogoutButton: View
{
  let action: () -> Void
  
  var body: some View
  {
    Button(.logOut, action: action)
      .style(Styles.link)
      .underline()
  }
}


// MARK: - Preview
#Preview { PreviewBox { LogoutButton {} } }

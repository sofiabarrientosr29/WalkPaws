import SwiftUI

struct SearchTypePicker: View
{
  @Binding var selection: SearchType
  
  var body: some View
  {
    HStack(spacing: 10)
    {
      SketchOption(title: .shelters, icon: Image(.icnHome), isSelected: selection == .shelters, seed: 2) { selection = .shelters }
      SketchOption(title: .dogs, icon: Image(.icnPawDarkGreen), isSelected: selection == .dogs, seed: 5) { selection = .dogs }
      SketchOption(title: .users, icon: Image(.icnUserFilter), isSelected: selection == .users, seed: 3) { selection = .users }
    }
  }
}


// MARK: - Preview
#Preview { PreviewBox { SearchTypePicker(selection: .constant(.shelters)) } }

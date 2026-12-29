import SwiftUI

struct SearchTypePicker: View
{
    @Binding var selection: SearchType
    
    var body: some View
    {
        HStack(spacing: 10)
        {
            SketchOption(title: .shelters, icon: Image("icn_home"), isSelected: selection == .shelters, seed: 2) { selection = .shelters }
            SketchOption(title: .dogs, icon: Image("icn_paw_darkGreen"), isSelected: selection == .dogs, seed: 5) { selection = .dogs }
            SketchOption(title: .users, icon: Image("icn_user_filter"), isSelected: selection == .users, seed: 3) { selection = .users }
        }
    }
}

import SwiftUI

struct MainHeader: View
{
    let showsLine: Bool
    
    var body: some View
    {
        HStack(spacing: 8)
        {
            Image("logo")
                .resizable()
                .scaledToFit()
                .frame(width: 48, height: 48)
                .accessibilityHidden(true)
            
            Text("WalkPaws")
                .font(Fonts.hand(21))
                .foregroundStyle(Colors.darkGreen)
            
            Spacer()
            NoticeBell()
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

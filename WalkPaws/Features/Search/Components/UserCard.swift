import SwiftUI

struct UserCard: View
{
    let profile: PublicProfile
    let isFollowing: Bool
    var isLoading = false
    var isMe = false
    let onFollow: () -> Void
    
    var body: some View
    {
        VStack(spacing: 0)
        {
            Color.clear
                .frame(height: 74)
                .overlay { Image("img_user_placeholder").resizable().scaledToFill() }
                .clipShape(SketchShape(radius: 14, seed: 5))
                .accessibilityHidden(true)
            
            avatar.padding(.top, -34)
            
            Text(profile.name)
                .font(Fonts.hand(17))
                .foregroundStyle(Colors.darkGreen)
                .padding(.top, 6)
            
            Group
            {
                if isMe
                {
                    Text("Eres tú")
                        .font(Fonts.Manrope.bold(13))
                        .foregroundStyle(Colors.darkGreen)
                        .padding(.horizontal, 14)
                        .frame(height: 34)
                        .background(Colors.softYellow, in: .capsule)
                }
                else
                {
                    FollowButton(isFollowing: isFollowing, isLoading: isLoading, action: onFollow)
                }
            }
            .padding(.top, 10)
        }
        .lineLimit(1)
        .padding(10)
        .padding(.bottom, 4)
        .sketchCard(seed: UInt64(profile.name.count + 10))
    }
    
    private var avatar: some View
    {
        // Un color fijo para cada persona, según su nombre.
        let colors = [Colors.softOrange, Colors.softYellow, Colors.leaf]
        let index = profile.name.unicodeScalars.reduce(0) { $0 + Int($1.value) } % colors.count
        
        return Text(profile.first_name.prefix(1).uppercased())
            .font(Fonts.hand(28))
            .foregroundStyle(Colors.darkGreen)
            .frame(width: 64, height: 64)
            .background(colors[index], in: .circle)
            .overlay { SketchShape(radius: 32, seed: 7).stroke(Colors.darkGreen, lineWidth: 1.8) }
            .accessibilityHidden(true)
    }
}

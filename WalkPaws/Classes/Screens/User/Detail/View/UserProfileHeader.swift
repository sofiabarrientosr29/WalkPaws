import SwiftUI

struct UserProfileHeader: View
{
    @ObservedObject var state: UserProfileState
    let onFollow: () -> Void
    
    var body: some View
    {
        VStack(spacing: 0)
        {
            Color.clear
                .frame(height: 96)
                .overlay { Image("img_user_placeholder").resizable().scaledToFill() }
                .clipShape(SketchShape(radius: 18, seed: 5))
                .accessibilityHidden(true)
            
            UserAvatar(name: state.profile.name, url: state.avatarURL, size: 92).padding(.top, -48)
            
            Text(state.profile.name)
                .font(Fonts.hand(25))
                .foregroundStyle(Colors.darkGreen)
                .multilineTextAlignment(.center)
                .padding(.top, 8)
                .accessibilityAddTraits(.isHeader)
            
            ProfileIntro(city: state.profile.city, bio: state.profile.bio)
            FollowCounts(counts: state.counts).padding(.top, 12)
            
            if let currentUserId = state.currentUserId
            {
                if currentUserId == state.profile.id
                {
                    Text(.othersSeeProfile).style(Styles.text3).padding(.top, 4)
                }
                else if let isFollowing = state.isFollowing, !state.session.isShelter
                {
                    FollowButton(isFollowing: isFollowing, isLoading: state.isUpdatingFollow, action: onFollow).padding(.top, 12)
                }
            }
        }
        .padding(12)
        .padding(.bottom, 6)
        .sketchCard(seed: 41)
    }
}

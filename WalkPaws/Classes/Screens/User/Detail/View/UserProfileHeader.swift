import SwiftUI

struct UserProfileHeader: View
{
    @ObservedObject var state: UserProfileState
    let onFollow: () -> Void
    let onMessage: () -> Void
    let onUnblock: () -> Void
    let onFollows: (FollowKind) -> Void
    
    var body: some View
    {
        ProfileCover(height: 230)
        {
            Image(.imgUserPlaceholder).resizable().scaledToFill()
        }
        photo:
        {
            UserAvatar(name: state.profile.name, url: state.avatarURL, size: Constants.profilePhotoSize)
        }
        content:
        {
            ProfileName(name: state.profile.name, place: state.profile.city)
            if let bio = state.profile.bio { Text(bio).style(Styles.text2).multilineTextAlignment(.center).padding(.top, 8) }
            
            ProfileStats(items: [
                ProfileStat(icon: .icnPhoto, value: state.counts?.posts, title: .posts),
                ProfileStat(icon: .icnPeople, value: state.counts?.followers, title: .followers) { onFollows(.followers) },
                ProfileStat(icon: .icnHeartFill, value: state.counts?.following, title: .followedPeople) { onFollows(.following) }
            ])
            .padding(.top, 16)
            
            if state.isMe { Text(.othersSeeProfile).style(Styles.text3).padding(.top, 12) }
            else if state.isBlocked { ProfileButton(title: .unblock, isFilled: true, action: onUnblock).frame(maxWidth: 220).padding(.top, 16) }
            else if let isFollowing = state.isFollowing
            {
                HStack(spacing: 14)
                {
                    ProfileButton(title: isFollowing ? .following : .follow, icon: isFollowing ? .icnCheck : nil, isLoading: state.isUpdatingFollow, action: onFollow)
                    ProfileButton(title: .message, icon: .icnComment, isFilled: true, action: onMessage)
                }
                .padding(.top, 16)
            }
        }
    }
}

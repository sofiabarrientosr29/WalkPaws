import SwiftUI

struct ProfileHeader: View
{
    @ObservedObject var state: ProfileState
    let profile: Profile
    let onFollows: (FollowKind) -> Void
    let onEdit: () -> Void
    let onMessages: () -> Void
    
    var body: some View
    {
        ProfileCover
        {
            Image(.imgUserPlaceholder).resizable().scaledToFill()
        }
        photo:
        {
            ProfileAvatar(image: state.avatar, name: profile.firstName, size: Constants.profilePhotoSize)
        }
        content:
        {
            ProfileName(name: profile.name, place: profile.city)
            if let bio = profile.bio { Text(bio).style(Styles.text2).multilineTextAlignment(.center).padding(.top, 8) }
            
            if let date = profile.createdAt
            {
                Text(.memberSince(date.formatted(.dateTime.month(.wide).year().locale(LanguageManager.shared.locale))))
                    .style(Styles.note)
                    .padding(.top, 4)
            }
            
            ProfileStats(items: [
                ProfileStat(icon: .icnPawFill, value: state.walks.count, title: state.walks.count == 1 ? .walk : .walks),
                ProfileStat(icon: .icnPeople, value: state.counts?.followers, title: .followers) { onFollows(.followers) },
                ProfileStat(icon: .icnHeartFill, value: state.counts?.following, title: .followedPeople) { onFollows(.following) }
            ])
            .padding(.top, 16)
            
            HStack(spacing: 14)
            {
                ProfileButton(title: .editProfile, icon: .icnPencil, action: onEdit)
                ProfileButton(title: .messages, icon: .icnComment, isFilled: true, action: onMessages)
            }
            .padding(.top, 16)
        }
    }
}

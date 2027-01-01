import SwiftUI

struct ProfileHeader: View
{
  @ObservedObject var state: ProfileState
  let profile: Profile
  let onFollows: (FollowKind) -> Void
  let onEdit: () -> Void
  
  var body: some View
  {
    ProfileCover
    {
      ShelterPhoto(url: state.coverURL?.absoluteString, placeholder: .imgUserPlaceholder).opensPhotos([state.coverURL].compactMap(\.self).map { .url($0) })
    }
    photo:
    {
      ProfileAvatar(image: state.avatar, name: profile.firstName, size: Constants.profilePhotoSize)
        .opensPhotos([state.avatar].compactMap(\.self).map { .image($0) })
        .overlay(alignment: .trailing) { ProfileEditButton(action: onEdit) }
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
    }
  }
}


// MARK: - Preview
#Preview { PreviewBox { ProfileHeader(state: PreviewData.ownProfile, profile: PreviewData.profile, onFollows: { _ in }, onEdit: {}) } }

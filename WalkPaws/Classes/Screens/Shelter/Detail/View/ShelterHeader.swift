import SwiftUI

struct ShelterHeader: View
{
  @ObservedObject var state: ShelterDetailState
  let onFollow: () -> Void
  let onMessage: () -> Void
  let onUnblock: () -> Void
  let onFollowers: () -> Void
  
  var body: some View
  {
    ProfileCover(height: 260)
    {
      ShelterPhoto(url: state.shelter.coverURL?.absoluteString).opensPhotos([state.shelter.coverURL].compactMap(\.self).map { .url($0) })
    }
    photo:
    {
      UserAvatar(name: state.shelter.name, url: state.shelter.photoURL, size: Constants.profilePhotoSize)
        .opensPhotos([state.shelter.photoURL].compactMap(\.self).map { .url($0) })
    }
    content:
    {
      ProfileName(name: state.shelter.name, place: "\(state.shelter.address), \(state.shelter.city)")
      RatingLabel(shelter: state.shelter).padding(.top, 6)
      
      ProfileStats(items: [
        ProfileStat(icon: .icnPawFill, value: state.shelter.dogsCount, title: .dogs),
        ProfileStat(icon: .icnPeople, value: state.followers, title: .followers, action: onFollowers),
        ProfileStat(icon: .icnWalk, value: state.walksCount, title: .walks)
      ])
      .padding(.top, 16)
      
      if state.isBlocked { ProfileButton(title: .unblock, isFilled: true, action: onUnblock).frame(maxWidth: 220).padding(.top, 16) }
      else if !state.session.isShelter
      {
        HStack(spacing: 14)
        {
          ProfileButton(title: state.shelter.isFollowing == true ? .following : .follow, icon: state.shelter.isFollowing == true ? .icnCheck : nil, isLoading: state.isUpdatingFollow, action: onFollow)
          ProfileButton(title: .message, icon: .icnComment, isFilled: true, action: onMessage)
        }
        .padding(.top, 16)
      }
    }
  }
}


// MARK: - Preview
#Preview { PreviewBox { ShelterHeader(state: PreviewData.shelterDetail, onFollow: {}, onMessage: {}, onUnblock: {}, onFollowers: {}) } }

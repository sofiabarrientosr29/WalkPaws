import SwiftUI

struct ProfileHeader: View
{
    @ObservedObject var state: ProfileState
    let profile: Profile
    let onFollows: (FollowKind) -> Void
    let onEdit: () -> Void
    
    var body: some View
    {
        VStack(spacing: 0)
        {
            Color.clear
                .frame(height: 96)
                .overlay { Image("img_user_placeholder").resizable().scaledToFill() }
                .clipShape(SketchShape(radius: 18, seed: 5))
                .accessibilityHidden(true)
            
            ProfileAvatar(image: state.avatar, name: profile.firstName)
                .padding(.top, -48)
            
            Text(profile.name)
                .font(Fonts.hand(25))
                .foregroundStyle(Colors.darkGreen)
                .multilineTextAlignment(.center)
                .padding(.top, 8)
                .accessibilityAddTraits(.isHeader)
            
            Text(profile.email)
                .style(Styles.text2)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.top, 2)
            
            ProfileIntro(city: profile.city, bio: profile.bio)
            
            if let date = profile.createdAt
            {
                Text(.memberSince(date.formatted(.dateTime.month(.wide).year().locale(LanguageManager.shared.locale))))
                    .style(Styles.note)
                    .padding(.top, 4)
            }
            
            FollowCounts(counts: state.counts) { onFollows($0) }
                .padding(.top, 12)
            
            Button(action: onEdit)
            {
                Label(.editProfile, systemImage: "pencil")
                    .style(Styles.button)
                    .padding(.horizontal, 18)
                    .frame(height: 42)
                    .sketchCard(fill: Colors.leaf, radius: 21, seed: 9)
                    .contentShape(.capsule)
            }
            .buttonStyle(.plain)
            .padding(.top, 12)
        }
        .padding(12)
        .padding(.bottom, 6)
        .sketchCard(seed: 41)
    }
}

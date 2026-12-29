import SwiftUI

struct ShelterHeader: View
{
    @ObservedObject var state: ShelterDetailState
    let onFollow: () -> Void
    
    var body: some View
    {
        HStack(alignment: .top)
        {
            VStack(alignment: .leading, spacing: 6)
            {
                Text(state.shelter.name)
                    .style(Styles.title3)
                    .accessibilityAddTraits(.isHeader)
                
                Text(verbatim: "\(state.shelter.address), \(state.shelter.city)")
                    .style(Styles.detail2)
                
                RatingLabel(shelter: state.shelter)
            }
            
            Spacer(minLength: 8)
            
            if !state.session.isShelter
            {
                FollowButton(isFollowing: state.shelter.isFollowing ?? false, isLoading: state.isUpdatingFollow, action: onFollow)
                    .padding(.top, 6)
            }
        }
    }
}

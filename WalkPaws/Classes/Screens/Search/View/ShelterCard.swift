import SwiftUI

struct ShelterCard: View
{
    let shelter: Shelter
    var distance: Double?
    var isLoading = false
    let onFollow: () -> Void
    
    var body: some View
    {
        HStack(alignment: .top, spacing: 12)
        {
            ShelterPhoto(url: shelter.profileImageUrl)
                .frame(width: 92, height: 104)
                .clipShape(SketchShape(radius: 16, seed: 8))
            
            VStack(alignment: .leading, spacing: 5)
            {
                Text(shelter.name)
                    .style(Styles.cellTitle)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                
                HStack(spacing: 3)
                {
                    Image("icn_location").resizable().scaledToFit().frame(width: 14, height: 14).accessibilityHidden(true)
                    Text(location).style(Styles.detail3).lineLimit(1)
                }
                
                RatingLabel(shelter: shelter)
                
                Spacer(minLength: 0)
                
                HStack(spacing: 8)
                {
                    dogsCount
                    Spacer(minLength: 0)
                    FollowButton(isFollowing: shelter.isFollowing ?? false, isLoading: isLoading, action: onFollow)
                }
            }
            .frame(height: 104)
        }
        .padding(12)
        .sketchCard(seed: UInt64(shelter.name.count + 10))
        .contentShape(.rect)
    }
    
    private var location: String
    {
        guard let distance else { return shelter.city }
        
        let text = Measurement(value: distance, unit: UnitLength.meters)
            .formatted(.measurement(width: .abbreviated, usage: .road).locale(LanguageManager.shared.locale))
        
        return tr(.cityAndDistance(shelter.city, text))
    }
    
    @ViewBuilder
    private var dogsCount: some View
    {
        if let count = shelter.dogsCount, count > 0
        {
            HStack(spacing: 5)
            {
                Image("icn_paw_darkGreen").resizable().scaledToFit().frame(width: 16, height: 16).accessibilityHidden(true)
                Text(count == 1 ? .oneDog : .dogsCount(count)).style(Styles.tag)
            }
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, 10)
            .frame(height: 30)
            .background(Colors.superLightGreen, in: .capsule)
        }
    }
}

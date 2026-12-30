import SwiftUI

struct ShelterWalkRow: View
{
    let walk: ShelterWalk
    var showsDog = true
    let onWalk: (ShelterWalk) -> Void
    
    var body: some View
    {
        let walker = ShelterManager.shared.people[walk.userId]
        
        Button { onWalk(walk) } label:
        {
            VStack(spacing: 12)
            {
                HStack(spacing: 12)
                {
                    if showsDog, let dog = ShelterManager.shared.dog(walk.dogId) { DogPortrait(dog: dog, size: 52) }
                    else { UserAvatar(name: walker?.name ?? "?", url: ShelterManager.shared.avatarURL(of: walker), size: 44) }
                    
                    VStack(alignment: .leading, spacing: 1)
                    {
                        if showsDog, let dog = ShelterManager.shared.dog(walk.dogId) { Text(dog.name).style(Styles.cellTitle) }
                        
                        Text(walker?.name ?? tr(.walker))
                            .font(showsDog ? Fonts.Manrope.medium(14) : Fonts.hand(17))
                            .foregroundStyle(showsDog ? Colors.green : Colors.darkGreen)
                        
                        Text(walk.startedAt, format: .dateTime.day().month(.wide).hour().minute()).style(Styles.date)
                    }
                    .lineLimit(1)
                    
                    Spacer(minLength: 0)
                    Image(.icnChevronRight).iconSize(18).foregroundStyle(Colors.green).accessibilityHidden(true)
                }
                
                if walk.isOngoing
                {
                    HStack(spacing: 6)
                    {
                        Image(.icnWalk).iconSize(18).foregroundStyle(Colors.orange)
                        Text(.walkingSince(walk.duration.durationText)).foregroundStyle(Colors.darkGreen)
                    }
                    .font(Fonts.Manrope.bold(14))
                    .frame(maxWidth: .infinity)
                    .frame(height: 34)
                    .background(Colors.softYellow, in: .capsule)
                }
                else if walk.status == .completed { WalkFacts(meters: walk.distance, duration: walk.duration) }
                else { Text(.theEndWasntRecorded).style(Styles.detail3).frame(maxWidth: .infinity, alignment: .leading) }
            }
            .padding(12)
            .sketchCard(seed: UInt64(walk.distance % 40 + 12))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

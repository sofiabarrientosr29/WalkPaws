import SwiftUI

struct ProfileHistory: View
{
    @ObservedObject var state: ProfileState
    let onWalk: () -> Void
    let onWalkDetail: (Walk) -> Void
    let onDog: (Dog?, Shelter?) -> Void
    
    var body: some View
    {
        LazyVStack(spacing: 14)
        {
            ScrollView(.horizontal, showsIndicators: false)
            {
                HStack(spacing: 10)
                {
                    ForEach(ProfileTab.allCases, id: \.self)
                    {
                        item in
                        Button { state.tab = item } label: { SketchChip(title: item.title, icon: item.icon, isOn: state.tab == item) }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(state.tab == item ? .isSelected : [])
                    }
                }
                .padding(.vertical, 2)
            }
            .scrollClipDisabled()
            .padding(.bottom, 4)
            
            switch state.tab
            {
            case .walks:
                if state.walks.isEmpty
                {
                    DoodleMessage(image: .dogWalk, title: .firstWalkWaiting, message: .walkedDogsHere)
                    PrimaryButton(title: .startAWalk, action: onWalk)
                }
                
                ForEach(state.walks)
                {
                    walk in
                    Button { onWalkDetail(walk) } label: { WalkRow(walk: walk) }.buttonStyle(.plain)
                }
                
            case .favorites:
                if state.favorites.isEmpty
                {
                    DoodleMessage(image: .dogSit, title: .noFavouritesYet, message: .saveFavouritesHere)
                }
                
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible())], spacing: 14)
                {
                    ForEach(state.favorites) { dog in row(dog, dog.shelter) { DogCard(dog: dog) } }
                }
                
            case .achievements:
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible())], spacing: 14)
                {
                    ForEach(Achievement.all(walks: state.walks, donated: state.donatedPoints)) { AchievementCard(achievement: $0) }
                }
                
            case .donations:
                if state.donations.isEmpty
                {
                    DoodleMessage(image: .dogSit, title: .youHaventDonatedYet, message: .givePointsToDog)
                }
                
                ForEach(state.donations)
                {
                    donation in
                    row(donation.dog, donation.dog?.shelter) { DonationRow(donation: donation) }
                }
            }
        }
    }
    
    /// Al tocar una fila se abre la ficha del perro.
    private func row(_ dog: Dog?, _ shelter: Shelter?, @ViewBuilder content: () -> some View) -> some View
    {
        Button
        {
            onDog(dog, shelter)
        }
        label: { content() }
        .buttonStyle(.plain)
    }
}

import SwiftUI

struct SearchResults: View
{
    @ObservedObject var state: SearchState
    let onSearch: () async -> Void
    let onShelter: (Shelter) -> Void
    let onDog: (Dog) -> Void
    let onProfile: (PublicProfile) -> Void
    let onFollowShelter: (Shelter) -> Void
    let onFollowProfile: (PublicProfile) -> Void
    
    var body: some View
    {
        if state.isEmpty
        {
            SearchEmpty(state: state, onSearch: onSearch)
                .frame(maxWidth: .infinity)
                .padding(.top, 24)
        }
        else if state.query.type == .shelters
        {
            let shelters = state.visibleShelters
            
            LazyVStack(alignment: .leading, spacing: 16)
            {
                Text(shelters.count == 1 ? .oneShelter : .sheltersCount(shelters.count))
                    .style(Styles.cellTitle)
                
                ForEach(shelters)
                {
                    shelter in
                    ShelterCard(
                        shelter: shelter,
                        distance: state.location.distance(to: shelter),
                        isLoading: state.loadingFollowIds.contains(shelter.id)
                    )
                    {
                        onFollowShelter(shelter)
                    }
                    .onTapGesture { onShelter(shelter) }
                    .accessibilityAction(named: .viewShelter) { onShelter(shelter) }
                }
            }
        }
        else if state.query.type == .dogs
        {
            let dogs = state.visibleDogs
            
            Text(dogs.count == 1 ? .oneDog : .dogsCount(dogs.count))
                .style(Styles.cellTitle)
            
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible())], spacing: 16)
            {
                ForEach(dogs)
                {
                    dog in
                    Button { onDog(dog) } label: { DogCard(dog: dog) }
                        .buttonStyle(.plain)
                }
            }
        }
        else
        {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible())], spacing: 16)
            {
                ForEach(state.profiles)
                {
                    profile in
                    UserCard(
                        profile: profile,
                        avatarURL: profile.avatarPath.flatMap { state.avatarURLs[$0] },
                        isFollowing: state.followingIds.contains(profile.id),
                        isLoading: state.loadingFollowIds.contains(profile.id),
                        isMe: profile.id == state.currentUserId
                    )
                    {
                        onFollowProfile(profile)
                    }
                    .onTapGesture { onProfile(profile) }
                    .accessibilityAction(named: .viewProfile) { onProfile(profile) }
                }
            }
        }
    }
}

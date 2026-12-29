import SwiftUI

struct HomeFeatured: View
{
    @ObservedObject var state: HomeState
    let onSearch: (SearchType, ShelterFilter?) -> Void
    let onDog: (Dog) -> Void
    
    var body: some View
    {
        VStack(alignment: .leading, spacing: 10)
        {
            HStack(alignment: .firstTextBaseline)
            {
                Text(.theyreWaitingForYou)
                    .font(Fonts.hand(23))
                    .accessibilityAddTraits(.isHeader)
                
                Spacer()
                
                Button(.seeAll) { onSearch(.dogs, nil) }
                    .font(Fonts.Manrope.bold(14))
                    .underline()
            }
            .foregroundStyle(Colors.darkGreen)
            .padding(.horizontal, 20)
            
            if state.dogs.isEmpty
            {
                featuredPlaceholder.frame(maxWidth: .infinity, minHeight: 120)
            }
            else
            {
                DogRow(dogs: state.dogs, onDog: onDog)
            }
        }
    }
    
    @ViewBuilder
    private var featuredPlaceholder: some View
    {
        if !state.hasLoaded
        {
            ProgressView().tint(Colors.darkGreen)
        }
        else
        {
            Text(state.hasError ? .dogsNotLoadedRetry : .noDogsWaiting)
                .style(Styles.detail1)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
        }
    }
}

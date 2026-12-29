import SwiftUI

struct HomeWalkCard: View
{
    @ObservedObject var state: HomeState
    let onWalk: () -> Void
    
    var body: some View
    {
        Button(action: onWalk)
        {
            HStack(spacing: 8)
            {
                VStack(alignment: .leading, spacing: 4)
                {
                    Text(state.manager.active == nil ? .startAWalk : .walkInProgress)
                        .style(Styles.section)
                    
                    Text(state.manager.active.map { .walkingWithYou($0.dog.name) } ?? .pickShelterAndDog)
                        .style(Styles.text3)
                    
                    Image(systemName: "arrow.right")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Colors.beis)
                        .frame(width: 36, height: 36)
                        .background(Colors.orange, in: SketchShape(radius: 18, seed: 3))
                        .padding(.top, 4)
                        .accessibilityHidden(true)
                }
                .multilineTextAlignment(.leading)
                
                Spacer(minLength: 0)
                
                DoodleArt(.leash).frame(width: 122)
            }
            .padding(16)
            .sketchCard(fill: Colors.softOrange, seed: 21)
        }
        .buttonStyle(.plain)
    }
}

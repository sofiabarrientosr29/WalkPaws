import SwiftUI

/// Explica qué falta para poder empezar, o deja empezar.
struct DogWalkBar: View
{
    @ObservedObject var state: DogDetailState
    let onWalk: () -> Void
    let onDirections: () -> Void
    
    var body: some View
    {
        VStack(spacing: 10)
        {
            if !state.dog.canWalk
            {
                hint(state.dog.isWalking ? .dogIsWalking(state.dog.name) : state.dog.statusNote.map { .text($0) } ?? .dogCantWalk(state.dog.name))
            }
            else if state.manager.active != nil
            {
                hint(.walkAlreadyActive)
            }
            else if state.manager.isDenied
            {
                LocationNotice(message: .turnOnLocation)
            }
            else if state.manager.isImprecise
            {
                LocationNotice(message: .turnOnPreciseLocation)
            }
            else if state.manager.isNear(state.shelter)
            {
                PrimaryButton(title: .walkDog(state.dog.name), isLoading: state.manager.isBusy) { onWalk() }
            }
            else if let distance = state.manager.distance(to: state.shelter)
            {
                hint(.tooFarFromShelter(distance.distanceText))
                
                PrimaryButton(title: .directions, action: onDirections)
            }
            else
            {
                HStack(spacing: 10)
                {
                    ProgressView().tint(Colors.darkGreen)
                    hint(.findingYourLocation)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 20)
        .padding(.top, 14)
        .padding(.bottom, 8)
        .background { Colors.beis.ignoresSafeArea(edges: .bottom) }
        .overlay(alignment: .top) { Colors.leaf.frame(height: 1) }
    }
    
    private func hint(_ text: LocalizedStringResource) -> some View
    {
        Text(text)
            .style(Styles.message)
            .multilineTextAlignment(.center)
    }
}

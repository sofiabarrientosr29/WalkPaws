import PhotosUI
import SwiftUI

struct PostWalkField: View
{
    @ObservedObject var state: CreatePostState
    let onWalk: () -> Void
    
    var body: some View
    {
        if let walk = state.walk
        {
            VStack(spacing: 12)
            {
                WalkHighlight(dog: walk.dog, shelter: walk.shelter, meters: walk.distance, duration: walk.duration, route: state.route)
                
                HStack(spacing: 24)
                {
                    link(.changeWalk) { onWalk() }
                    link(.remove) { withAnimation { state.walk = nil } }
                }
            }
            .padding(16)
            .sketchCard(seed: 45)
        }
        else
        {
            Button { onWalk() } label:
            {
                Label(.chooseWalkFromHistory, systemImage: "pawprint.fill")
                    .style(Styles.button)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .sketchCard(fill: Colors.softYellow, seed: 19)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
    }
    
    private func link(_ title: LocalizedStringResource, action: @escaping () -> Void) -> some View
    {
        Button(title, action: action)
            .style(Styles.fieldLabel)
            .underline()
    }
}

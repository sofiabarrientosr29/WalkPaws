import SwiftUI

struct FollowButton: View
{
    let isFollowing: Bool
    var isLoading = false
    let action: () -> Void
    
    var body: some View
    {
        Button(action: action)
        {
            Text(isFollowing ? "Siguiendo" : "+ Seguir")
                .font(Fonts.Manrope.bold(13))
                .foregroundStyle(isFollowing ? Colors.beis : Colors.darkGreen)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, 6)
                .frame(width: 88, height: 34)
                .sketchCard(fill: isFollowing ? Colors.darkGreen : .clear, lineWidth: 1.5, radius: 17, seed: 4, offset: 0)
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .disabled(isLoading)
        .opacity(isLoading ? 0.5 : 1)
    }
}

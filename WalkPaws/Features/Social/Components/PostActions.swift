import SwiftUI

/// Me gusta y número de comentarios.
struct PostActions: View
{
    let likes: Int
    let comments: Int
    let isLiked: Bool
    let onLike: () -> Void
    let onComment: () -> Void
    
    var body: some View
    {
        HStack(spacing: 22)
        {
            button(likes, icon: isLiked ? "heart.fill" : "heart", color: isLiked ? Colors.orange : Colors.darkGreen, action: onLike)
                .symbolEffect(.bounce, value: isLiked)
                .sensoryFeedback(.impact(weight: .light), trigger: isLiked)
                .accessibilityLabel("Me gusta")
                .accessibilityValue("\(likes)")
                .accessibilityAddTraits(isLiked ? .isSelected : [])
            
            button(comments, icon: "bubble.left", color: Colors.darkGreen, action: onComment)
                .accessibilityLabel("Comentarios")
                .accessibilityValue("\(comments)")
            
            Spacer(minLength: 0)
        }
    }
    
    private func button(_ count: Int, icon: String, color: Color, action: @escaping () -> Void) -> some View
    {
        Button(action: action)
        {
            HStack(spacing: 7)
            {
                Image(systemName: icon).font(.system(size: 20, weight: .semibold)).foregroundStyle(color)
                Text(count, format: .number).font(Fonts.Manrope.bold(15)).foregroundStyle(Colors.darkGreen).contentTransition(.numericText())
            }
            .frame(minHeight: 40)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

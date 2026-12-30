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
            button(likes, icon: isLiked ? .icnHeartFill : .icnHeart, color: isLiked ? Colors.orange : Colors.darkGreen, action: onLike)
                .bounce(isLiked)
                .sensoryFeedback(.impact(weight: .light), trigger: isLiked)
                .accessibilityLabel(.like)
                .accessibilityValue(Text(verbatim: "\(likes)"))
                .accessibilityAddTraits(isLiked ? .isSelected : [])
            
            button(comments, icon: .icnComment, color: Colors.darkGreen, action: onComment)
                .accessibilityLabel(.comments)
                .accessibilityValue(Text(verbatim: "\(comments)"))
            
            Spacer(minLength: 0)
        }
    }
    
    private func button(_ count: Int, icon: ImageResource, color: Color, action: @escaping () -> Void) -> some View
    {
        Button(action: action)
        {
            HStack(spacing: 7)
            {
                Image(icon).iconSize(26).foregroundStyle(color)
                Text(count, format: .number).style(Styles.button).contentTransition(.numericText())
            }
            .frame(minHeight: 40)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

import SwiftUI

struct ReviewCard: View
{
    @ObservedObject var state: ReviewsState
    let review: Review
    let onProfile: (PublicProfile) -> Void
    
    var body: some View
    {
        let author = state.authors[review.userId]
        
        return VStack(alignment: .leading, spacing: 6)
        {
            Button { if let author { onProfile(author) } } label:
            {
                Text(review.userId == state.currentUserId ? tr(.you) : author?.name ?? tr(.walkpawsUser))
                    .font(Fonts.hand(16))
                    .foregroundStyle(Colors.darkGreen)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .allowsHitTesting(author != nil)
            
            HStack
            {
                StarsRow(rating: review.rating)
                
                Spacer()
                
                if let date = review.createdAt
                {
                    Text(date, format: .dateTime.day().month().year())
                        .style(Styles.date)
                }
            }
            
            if let comment = review.comment, !comment.isEmpty
            {
                Text(comment).style(Styles.body2)
            }
        }
        .padding(14)
        .sketchCard(seed: 17)
    }
}

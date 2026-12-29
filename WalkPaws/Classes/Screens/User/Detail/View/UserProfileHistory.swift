import SwiftUI

struct UserProfileHistory: View
{
    @ObservedObject var state: UserProfileState
    @ObservedObject var posts: SocialState
    let list: AnyView
    
    var body: some View
    {
        if state.isLoading
        {
            ProgressView().tint(Colors.darkGreen).padding(.top, 40)
        }
        else if state.hasError || posts.hasError
        {
            DoodleMessage(image: .dogSearch, title: .weLostTheTrail, message: .userNotLoadedRetry)
        }
        else
        {
            switch state.tab
            {
            case .posts:
                if posts.posts.isEmpty { DoodleMessage(image: .dogSit, title: .noPostsYet, message: .sharedPostsHere) }
                list
                
            case .reviews:
                if state.reviews.isEmpty { DoodleMessage(image: .dogSit, title: .noReviewsHere, message: .writtenReviewsHere) }
                LazyVStack(spacing: 14) { ForEach(state.reviews) { card($0) } }
                
            case .walks:
                if !state.profile.walksPublic
                {
                    DoodleMessage(image: .dogWalk, title: .privateWalks, message: state.currentUserId == state.profile.id ? .onlyYouSeeHistory : .historyIsPrivate)
                }
                else if state.walks.isEmpty
                {
                    DoodleMessage(image: .dogWalk, title: .noWalksYet, message: .finishedWalksHere)
                }
                
                LazyVStack(spacing: 14) { ForEach(state.walks) { WalkRow(walk: $0) } }
            }
        }
    }
    
    private func card(_ review: UserReview) -> some View
    {
        VStack(alignment: .leading, spacing: 6)
        {
            Text(review.subject).style(Styles.cellTitle)
            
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

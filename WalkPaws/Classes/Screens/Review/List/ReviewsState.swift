import Combine
import Foundation

@MainActor
class ReviewsState: ObservableObject
{
    @Published var reviews: [Review] = []
    @Published var authors: [UUID: PublicProfile] = [:]
    @Published var currentUserId: UUID?
    @Published var isLoading = true
    @Published var hasError = false
    
    let session = AppSingleton.shared
    
    
    // MARK: - Others
    var myReview: Review?
    {
        reviews.first { $0.userId == currentUserId }
    }
}

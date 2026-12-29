import Combine
import Foundation

class ReviewsViewModel: BaseViewModel
{
    @Published var state = ReviewsState()
    
    let request = ReviewRequest()
    private let subject: ReviewRequest.Subject
    private let name: String
    private let onLoad: ([Review]) -> Void
    
    
    // MARK: - Init
    init(subject: ReviewRequest.Subject, name: String, onLoad: @escaping ([Review]) -> Void)
    {
        self.subject = subject
        self.name = name
        self.onLoad = onLoad
        super.init()
    }
    
    
    // MARK: - Methods
    func load() async
    {
        do
        {
            state.currentUserId = try await AuthRequest().getUserId()
            state.reviews = try await request.getReviews(subject)
            state.hasError = false
            onLoad(state.reviews)
            
            // Sin los nombres, las reseñas se leen igual.
            let profiles = (try? await ProfileRequest().getProfiles(state.reviews.map(\.userId))) ?? []
            state.authors = Dictionary(uniqueKeysWithValues: profiles.map { ($0.id, $0) })
        }
        catch
        {
            guard !Task.isCancelled else { return }
            state.hasError = true
        }
        
        state.isLoading = false
    }
    
    func edit()
    {
        push(ReviewEditorScreen(subject: subject, name: name, review: state.myReview, onChange: load))
    }
}

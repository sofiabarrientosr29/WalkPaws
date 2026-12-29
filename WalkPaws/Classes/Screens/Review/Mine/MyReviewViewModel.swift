import Combine

class MyReviewViewModel: BaseViewModel
{
    @Published var state = MyReviewState()
    
    let request = ReviewRequest()
    
    
    // MARK: - Init
    init(dog: Dog)
    {
        super.init()
        state.dog = dog
    }
    
    
    // MARK: - Methods
    func load() async
    {
        if let userId = try? await AuthRequest().getUserId()
        {
            state.review = (try? await request.getReviews(.dog(state.dog.id)))?.first { $0.userId == userId }
        }
        
        state.hasLoaded = true
    }
}

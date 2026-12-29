import Combine
import Foundation

class WalkSummaryViewModel: BaseViewModel
{
    @Published var state: WalkSummaryState
    
    private let onClose: () -> Void
    
    
    // MARK: - Init
    init(summary: WalkManager.Summary, onClose: @escaping () -> Void)
    {
        state = WalkSummaryState(summary: summary)
        self.onClose = onClose
        super.init()
    }
    
    
    // MARK: - Methods
    /// Solo se ofrece una vez, al terminar.
    func offerPost()
    {
        guard state.summary.offersPost else { return }
        WalkManager.shared.summary?.offersPost = false
        
        showAlert(AppAlert(
            title: .youveFinishedYourWalk,
            message: .shareWalkQuestion(state.summary.dog.name),
            image: .dogWalk,
            actions: [
                AppAlert.Action(title: .createPost) { self.post() },
                AppAlert.Action(title: .notNow, style: .cancel)
            ]
        ))
    }
    
    func post()
    {
        // Al terminar, Supabase devuelve el paseo sin el perro ni el refugio.
        var walk = state.summary.walk
        walk.dog = state.summary.dog
        walk.shelter = state.summary.shelter
        
        push(CreatePostScreen(walk: walk) { self.state.hasPosted = true })
    }
    
    func review()
    {
        push(MyReviewScreen(dog: state.summary.dog))
    }
    
    func close()
    {
        onClose()
    }
}

import Combine
import Foundation

class ReviewEditorViewModel: BaseViewModel
{
    @Published var state = ReviewEditorState()
    
    let request = ReviewRequest()
    private let subject: ReviewRequest.Subject
    private let onChange: () async -> Void
    
    
    // MARK: - Init
    init(subject: ReviewRequest.Subject, name: String, review: Review?, onChange: @escaping () async -> Void = {})
    {
        self.subject = subject
        self.onChange = onChange
        super.init()
        
        state.name = name
        state.review = review
        state.rating = review?.rating ?? 0
        state.comment = review?.comment ?? ""
    }
    
    
    // MARK: - Methods
    func save()
    {
        let text = state.comment.trimmed
        perform { [self] in try await request.saveReview(subject, rating: state.rating, comment: text.isEmpty ? nil : text) }
    }
    
    private func delete()
    {
        perform { [self] in try await request.deleteReview(subject) }
    }
    
    private func perform(_ change: @escaping () async throws -> Void)
    {
        state.isSaving = true
        
        Task
        {
            defer { state.isSaving = false }
            
            do
            {
                try await change()
                await onChange()
                pop()
            }
            catch
            {
                showError(error, title: .errorTitle, text: .changeNotSaved)
            }
        }
    }
    
    func confirmDelete()
    {
        showAlert(.confirm(.deleteReviewQuestion, message: .thisCantBeUndone, accept: .erase, isDestructive: true, action: delete))
    }
}

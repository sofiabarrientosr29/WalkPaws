import Combine
import Foundation

class DonatePointsViewModel: BaseViewModel
{
    @Published var state = DonatePointsState()
    
    let request = PointsRequest()
    
    
    // MARK: - Init
    init(dog: Dog)
    {
        super.init()
        state.dog = dog
    }
    
    
    // MARK: - Methods
    func loadBalance() async
    {
        state.hasError = false
        
        do { state.balance = try await request.getBalance() }
        catch
        {
            guard !Task.isCancelled else { return }
            state.hasError = true
        }
    }
    
    private func donate()
    {
        let amount = state.points
        state.isSending = true
        
        Task
        {
            defer { state.isSending = false }
            
            do
            {
                state.balance = try await request.donate(amount, to: state.dog.id)
                state.donated = amount
            }
            catch
            {
                showError(error, title: .couldntDonate)
            }
        }
    }
    
    func confirmDonate()
    {
        showAlert(.confirm(.donateConfirmation(state.points.pointsText, state.dog.name), message: .thisCantBeUndone, accept: .donate, action: donate))
    }
}

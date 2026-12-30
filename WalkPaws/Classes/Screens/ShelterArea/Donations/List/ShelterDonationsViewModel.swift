import Combine
import Foundation

class ShelterDonationsViewModel: BaseViewModel
{
    @Published var state = ShelterDonationsState()
    
    let request = ShelterAccountRequest()
    
    
    // MARK: - Methods
    func confirmCollect(_ dog: Dog)
    {
        showAlert(.confirm(.collectConfirmation(dog.operationRaised.euros), message: .collectInfo, accept: .collect) { self.collect(dog) })
    }
    
    private func collect(_ dog: Dog)
    {
        state.collecting = dog.id
        
        Task
        {
            defer { state.collecting = nil }
            
            do
            {
                try await request.collect(dog.id)
                await ShelterManager.shared.load()
            }
            catch
            {
                showError(error, title: .couldntCollect)
            }
        }
    }
    
    func load() async
    {
        await ShelterManager.shared.load()
    }
    
    func openAllDonations()
    {
        push(DonationHistoryScreen())
    }
    
    func sendInvoice(_ payout: OperationPayout)
    {
        push(InvoiceScreen(payout: payout))
    }
}

import Combine
import Foundation

class InvoiceViewModel: BaseViewModel
{
    @Published var state = InvoiceState()
    
    let request = ShelterAccountRequest()
    
    
    // MARK: - Init
    init(payout: OperationPayout)
    {
        super.init()
        state.payout = payout
    }
    
    
    // MARK: - Methods
    func send()
    {
        guard let document = state.document else
        {
            showAlert(title: .invoiceMissing, text: .attachInvoice)
            return
        }
        
        state.isSending = true
        
        Task
        {
            defer { state.isSending = false }
            
            do
            {
                try await request.sendInvoice(document, payoutId: state.payout.id)
                await ShelterManager.shared.load()
                pop()
            }
            catch
            {
                showError(error, title: .couldntSend)
            }
        }
    }
}

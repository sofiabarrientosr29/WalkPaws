import Combine

class ReportViewModel: BaseViewModel
{
    @Published var state = ReportState()
    
    
    // MARK: - Init
    init(account: Account)
    {
        super.init()
        state.account = account
    }
    
    
    // MARK: - Methods
    func send()
    {
        state.isSending = true
        
        Task
        {
            defer { state.isSending = false }
            
            do
            {
                try await AccountRequest().report(state.account.id, reason: state.reason, details: state.details.trimmed)
                showAlert(title: .reportSent, text: .reportSentInfo, onAccept: pop)
            }
            catch
            {
                showError(error, title: .couldntSend)
            }
        }
    }
}

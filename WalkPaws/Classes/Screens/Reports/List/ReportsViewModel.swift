import Combine
import Foundation

class ReportsViewModel: BaseViewModel
{
    @Published var state = ReportsState()
    
    let request = AccountRequest()
    
    
    // MARK: - Methods
    func load() async
    {
        do
        {
            let reports = try await request.getReports()
            let ids = Set(reports.flatMap { [$0.reporterId, $0.reportedId] })
            state.accounts = Dictionary(try await request.getAccounts(Array(ids)).map { ($0.id, $0) }) { $1 }
            state.reports = reports
            state.hasError = false
        }
        catch
        {
            guard !Task.isCancelled else { return }
            state.hasError = state.reports == nil
        }
    }
    
    func review(_ report: UserReport, _ status: ReportStatus)
    {
        Task
        {
            do
            {
                try await request.review(report.id, status: status)
                await load()
            }
            catch
            {
                showError(error, title: .couldntSave)
            }
        }
    }
}

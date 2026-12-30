import Combine

class ReportState: ObservableObject
{
    @Published var account = Account()
    @Published var reason = ReportReason.spam
    @Published var details = ""
    @Published var isSending = false
}

import Foundation

/// Lo que decide el administrador. El aviso es ficticio: solo queda anotado.
enum ReportStatus: String
{
    case pending, dismissed, warned
    
    var title: LocalizedStringResource
    {
        switch self
        {
        case .pending: .reportPending
        case .dismissed: .reportDismissed
        case .warned: .reportWarned
        }
    }
}

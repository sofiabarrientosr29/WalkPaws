import Combine
import Foundation

class WalkViewModel: BaseViewModel
{
    // MARK: - Methods
    func closeSummary()
    {
        WalkManager.shared.summary = nil
    }
}

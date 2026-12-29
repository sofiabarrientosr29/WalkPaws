import Combine
import Foundation

class WalkSummaryState: ObservableObject
{
    @Published var summary: WalkManager.Summary
    @Published var hasPosted = false
    
    
    // MARK: - Init
    init(summary: WalkManager.Summary)
    {
        self.summary = summary
    }
    
    
    // MARK: - Others
    var duration: String
    {
        let seconds = (summary.walk.endedAt ?? .now).timeIntervalSince(summary.walk.startedAt)
        return Duration.seconds(max(0, seconds)).formatted(.time(pattern: seconds >= 3600 ? .hourMinuteSecond : .minuteSecond))
    }
}

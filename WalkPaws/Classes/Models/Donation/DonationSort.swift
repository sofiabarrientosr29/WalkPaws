import Foundation

/// Cómo se ordenan las donaciones. `donors` las junta por persona, de quien más ha dado a quien menos.
enum DonationSort: CaseIterable
{
    case newest, donors, oldest, highest, lowest
    
    var title: LocalizedStringResource
    {
        switch self
        {
        case .newest: .newestFirst
        case .oldest: .oldestFirst
        case .donors: .topDonors
        case .highest: .highestAmount
        case .lowest: .lowestAmount
        }
    }
}

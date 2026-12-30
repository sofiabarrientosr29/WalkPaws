import Foundation

/// Todo lo que ha donado una persona.
struct Donor: Identifiable
{
    var id = UUID()
    var points = 0
    var count = 0
    
    
    // MARK: - Others
    /// De quien más ha dado a quien menos.
    static func ranking(_ donations: [ShelterDonation]) -> [Donor]
    {
        Dictionary(grouping: donations, by: \.userId)
            .map { Donor(id: $0, points: $1.reduce(0) { $0 + $1.points }, count: $1.count) }
            .sorted { ($0.points, $0.count, $0.id.uuidString) > ($1.points, $1.count, $1.id.uuidString) }
    }
}

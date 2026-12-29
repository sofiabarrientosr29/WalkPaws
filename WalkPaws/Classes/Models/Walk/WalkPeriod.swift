import Foundation

/// Fechas para filtrar el historial de paseos.
enum WalkPeriod: CaseIterable
{
    case all, week, month, year
    
    var title: LocalizedStringResource
    {
        switch self
        {
        case .all: .anyDate
        case .week: .lastWeek
        case .month: .lastMonth
        case .year: .lastYear
        }
    }
    
    var start: Date?
    {
        switch self
        {
        case .all: nil
        case .week: Calendar.current.date(byAdding: .day, value: -7, to: .now)
        case .month: Calendar.current.date(byAdding: .month, value: -1, to: .now)
        case .year: Calendar.current.date(byAdding: .year, value: -1, to: .now)
        }
    }
}

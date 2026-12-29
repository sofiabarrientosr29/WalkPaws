import Combine
import Foundation

class VisitEditorState: ObservableObject
{
    @Published var shelter: Shelter?
    @Published var dog: Dog?
    @Published var day = Date.now
    /// En minutos desde las 0:00.
    @Published var start = 10 * 60
    @Published var end = 11 * 60
    @Published var note = ""
    @Published var dogs: [Dog] = []
    @Published var isLoadingDogs = false
    @Published var isSending = false
    /// Se abrió desde un refugio: no se puede cambiar.
    @Published var isShelterFixed = false
    
    static let opening = 8 * 60
    static let closing = 21 * 60
    
    
    // MARK: - Others
    /// Cada media hora, sin las que ya han pasado.
    static func starts(on day: Date) -> [Int]
    {
        stride(from: opening, through: closing - 30, by: 30).filter { date($0, on: day) > .now }
    }
    
    static func date(_ minutes: Int, on day: Date) -> Date
    {
        Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: day) ?? day
    }
    
    var ends: [Int] { Array(stride(from: start + 30, through: min(start + 240, Self.closing), by: 30)) }
    
    var days: ClosedRange<Date>
    {
        let today = Calendar.current.startOfDay(for: .now)
        let first = Self.starts(on: today).isEmpty ? Calendar.current.date(byAdding: .day, value: 1, to: today) ?? today : today
        return first...(Calendar.current.date(byAdding: .day, value: Constants.maxVisitDays, to: today) ?? first)
    }
}

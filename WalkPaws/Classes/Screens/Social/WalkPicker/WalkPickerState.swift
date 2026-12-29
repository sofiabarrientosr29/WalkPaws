import Combine
import Foundation

class WalkPickerState: ObservableObject
{
    @Published var walks: [Walk] = []
    @Published var isLoading = true
    @Published var hasError = false
    @Published var text = ""
    @Published var dog: String?
    @Published var shelter: String?
    @Published var period = WalkPeriod.all
    
    
    // MARK: - Others
    var results: [Walk]
    {
        let search = text.trimmed
        let start = period.start
        
        return walks.filter
        {
            walk in
            (dog == nil || walk.dog?.name == dog)
                && (shelter == nil || walk.shelter?.name == shelter)
                && (start.map { walk.startedAt >= $0 } ?? true)
                && (search.isEmpty || [walk.dog?.name, walk.dog?.breed, walk.shelter?.name].contains { $0?.localizedStandardContains(search) == true })
        }
    }
    
    func names(_ name: KeyPath<Walk, String?>) -> [String]
    {
        Set(walks.compactMap { $0[keyPath: name] }).sorted()
    }
}

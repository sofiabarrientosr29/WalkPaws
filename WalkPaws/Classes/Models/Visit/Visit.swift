import Foundation

/// Propuesta para ir a un refugio un día, de una hora a otra. La responde el refugio.
struct Visit: Identifiable
{
    var id = UUID()
    var userId = UUID()
    var status = VisitStatus.pending
    var startsAt = Date.now
    var endsAt = Date.now
    var note: String?
    var answer: String?
    var shelter: Shelter?
    /// Sin perro, lo elige el refugio.
    var dog: Dog?
    
    
    // MARK: - Mapping
    static func mapping(_ params: Params) -> Visit
    {
        var visit = Visit()
        
        visit.id = UUID(params["id"] as? String) ?? visit.id
        visit.userId = UUID(params["user_id"] as? String) ?? visit.userId
        visit.status = VisitStatus.from(params["status"] as? String)
        visit.startsAt = (params["starts_at"] as? String)?.toDate() ?? visit.startsAt
        visit.endsAt = (params["ends_at"] as? String)?.toDate() ?? visit.endsAt
        visit.note = params["note"] as? String
        visit.answer = params["answer"] as? String
        visit.shelter = (params["shelter"] as? Params).map { Shelter.mapping($0) }
        visit.dog = (params["dog"] as? Params).map { Dog.mapping($0) }
        
        return visit
    }
    
    static func mappingArray(_ params: [Params]) -> [Visit]
    {
        params.map { Visit.mapping($0) }
    }
    
    
    // MARK: - Others
    /// Sigue en pie: esperando respuesta o confirmada.
    var isOpen: Bool { status == .accepted || (status == .pending && startsAt > .now) }
    var canChange: Bool { isOpen && startsAt > .now }
    
    
    // MARK: - Texts
    var statusText: LocalizedStringResource
    {
        switch status
        {
        case .pending: startsAt > .now ? .pending : .noReply
        case .accepted: .confirmed
        case .rejected: .declined
        case .cancelled: .cancelled
        }
    }
    
    /// "10:00 – 11:30"
    var hoursText: String { "\(startsAt.hourText) – \(endsAt.hourText)" }
    /// "mié, 30 dic · 10:00 – 11:30"
    var shortText: String { "\(startsAt.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).locale(LanguageManager.shared.locale))) · \(hoursText)" }
    var dayText: String { startsAt.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(LanguageManager.shared.locale)) }
}

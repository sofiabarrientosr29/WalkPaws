import Foundation

/// Propuesta para ir a un refugio un día, de una hora a otra. La responde el refugio.
nonisolated struct Visit: Decodable, Identifiable
{
    enum Status: String, Decodable { case pending, accepted, rejected, cancelled }
    
    let id: UUID
    let user_id: UUID
    let status: Status
    let starts_at: Date
    let ends_at: Date
    let note: String?
    let answer: String?
    
    let shelter: Shelter?
    /// Sin perro, lo elige el refugio.
    let dog: Dog?
    
    /// Sigue en pie: esperando respuesta o confirmada.
    var isOpen: Bool { status == .accepted || (status == .pending && starts_at > .now) }
    var canChange: Bool { isOpen && starts_at > .now }
}

// MARK: - Textos
@MainActor
extension Visit
{
    var statusText: String
    {
        switch status
        {
        case .pending: starts_at > .now ? tr("Pendiente") : tr("Sin respuesta")
        case .accepted: tr("Confirmada")
        case .rejected: tr("Rechazada")
        case .cancelled: tr("Cancelada")
        }
    }
    
    /// "10:00 – 11:30"
    var hoursText: String { "\(starts_at.hourText) – \(ends_at.hourText)" }
    /// "mié, 30 dic · 10:00 – 11:30"
    var shortText: String { "\(starts_at.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).locale(AppLanguage.shared.locale))) · \(hoursText)" }
    var dayText: String { starts_at.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguage.shared.locale)) }
}

@MainActor
extension Date
{
    var hourText: String { formatted(.dateTime.hour().minute().locale(AppLanguage.shared.locale)) }
}

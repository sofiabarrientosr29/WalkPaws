import Foundation

/// Datos tal como llegan de Supabase. Cada modelo los convierte en su `mapping`.
typealias Params = [String: Any]

extension UUID
{
    init?(_ string: String?)
    {
        guard let string else { return nil }
        self.init(uuidString: string)
    }
}

extension String
{
    /// Fecha y hora de Supabase, con o sin decimales en los segundos.
    func toDate() -> Date?
    {
        (try? Date(self, strategy: .iso8601.year().month().day().timeZone(separator: .colon).time(includingFractionalSeconds: true)))
            ?? (try? Date(self, strategy: .iso8601))
    }
}

import SwiftUI

/// Aviso de la campana. Se calcula con lo que ya hay en Supabase, no se guarda.
struct AppNotice: Identifiable
{
    enum Target
    {
        case visit(Visit)
        case post(Post)
        case dog(Dog, Shelter)
        case donations
        case managedDog(UUID)
    }
    
    /// Si cambia lo que cuenta el aviso, cambia el id y vuelve a salir como nuevo.
    let id: String
    let icon: String
    let fill: Color
    let title: String
    let detail: String
    /// Sin fecha es algo de ahora mismo y va el primero.
    let date: Date?
    let target: Target
}

/// Me gusta o comentario de otra persona en una publicación propia.
nonisolated struct PostActivity: Decodable
{
    let post_id: UUID
    let user_id: UUID
    let created_at: Date
    let body: String?
}

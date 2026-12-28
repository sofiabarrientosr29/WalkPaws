import Foundation

/// Publicación de Social. Los datos del paseo los copia Supabase del paseo real.
nonisolated struct Post: Decodable, Identifiable
{
    /// Supabase devuelve los totales dentro de una lista: [{"count": 3}].
    struct Total: Decodable { let count: Int }
    
    let id: UUID
    let user_id: UUID
    let title: String
    let description: String?
    let photo_paths: [String]
    let distance_m: Int?
    let duration_s: Int?
    let route: [[Double]]?
    let created_at: Date
    let dog: Dog?
    let shelter: Shelter?
    private var likes: [Total]
    private var comments: [Total]
    
    var likesCount: Int
    {
        get { likes.first?.count ?? 0 }
        set { likes = [Total(count: max(0, newValue))] }
    }
    
    var commentsCount: Int
    {
        get { comments.first?.count ?? 0 }
        set { comments = [Total(count: max(0, newValue))] }
    }
}

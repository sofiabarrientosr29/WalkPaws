import Foundation

/// Lo único que se ve de otras personas: nombre y foto. Nada de email ni teléfono.
nonisolated struct PublicProfile: Decodable, Identifiable
{
    let id: UUID
    let first_name: String
    let last_name: String
    let avatar_path: String?
    let walks_public: Bool
    let bio: String?
    let city: String?
    
    var name: String
    {
        "\(first_name) \(last_name)"
    }
}

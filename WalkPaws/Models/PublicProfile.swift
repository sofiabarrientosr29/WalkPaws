import Foundation

/// Lo único que se ve de otras personas: nada de email ni teléfono.
nonisolated struct PublicProfile: Decodable, Identifiable
{
    let id: UUID
    let first_name: String
    let last_name: String
    
    var name: String
    {
        "\(first_name) \(last_name)"
    }
}

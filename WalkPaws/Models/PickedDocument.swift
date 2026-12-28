import Foundation

/// Foto o PDF elegido para enviar.
nonisolated struct PickedDocument
{
    enum Kind { case jpeg, pdf }
    
    static let maxBytes = 10 * 1024 * 1024
    
    let name: String
    let kind: Kind
    let data: Data
}

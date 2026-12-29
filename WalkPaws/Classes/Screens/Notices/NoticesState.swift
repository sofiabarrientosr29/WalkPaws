import Combine
import Foundation

@MainActor
class NoticesState: ObservableObject
{
    /// Los que estaban sin leer al entrar: siguen marcados mientras se miran.
    @Published var fresh: Set<String> = []
    @Published var canAskPermission = false
    
    let store = NoticeManager.shared
}

import Combine
import Foundation

class FollowListState: ObservableObject
{
    @Published var kind = FollowKind.followers
    /// `nil` mientras carga.
    @Published var accounts: [Account]?
    @Published var hasError = false
}

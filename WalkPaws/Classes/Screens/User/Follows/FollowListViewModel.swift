import Combine
import Foundation

class FollowListViewModel: BaseViewModel
{
    @Published var state = FollowListState()
    
    let request = ProfileRequest()
    
    
    // MARK: - Init
    init(kind: FollowKind)
    {
        super.init()
        state.kind = kind
    }
    
    
    // MARK: - Methods
    func load() async
    {
        do
        {
            let list = switch state.kind
            {
            case .followers: try await request.getFollowers()
            case .following: try await request.getProfiles(Array(request.getFollowingIds())).sorted { $0.name < $1.name }
            }
            
            state.profiles = list
            state.hasError = false
            state.avatarURLs = (try? await PostRequest().getAvatarURLs(list.compactMap(\.avatarPath))) ?? [:]
        }
        catch
        {
            guard !Task.isCancelled else { return }
            state.hasError = state.profiles == nil
        }
    }
}

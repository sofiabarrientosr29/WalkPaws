import Combine
import Foundation

class UserProfileViewModel: BaseViewModel
{
  @Published var state = UserProfileState()
  
  let request = ProfileRequest()
  /// Sus publicaciones.
  let posts: SocialViewModel
  
  
  // MARK: - Init
  init(profile: PublicProfile)
  {
    let uiState = UIState()
    posts = SocialViewModel(userId: profile.id, uiState: uiState)
    super.init(uiState)
    state.profile = profile
  }
  
  
  // MARK: - Methods
  func load() async
  {
    do
    {
      let id = state.profile.id
      state.currentUserId = try await AuthRequest().getUserId()
      if let fresh = try await request.getProfiles([id]).first { state.profile = fresh }
      
      async let reviews = ReviewRequest().getReviews(by: id)
      async let walks = state.profile.walksPublic ? WalkRequest().getPublicWalks(of: id) : []
      async let following = request.getFollowingIds()
      async let loadPosts: Void = posts.load()
      
      (state.reviews, state.walks) = try await (reviews, walks)
      state.isFollowing = try await following.contains(id)
      await loadPosts
      state.counts = try? await request.getCounts(id)
      
      let paths = [state.profile.avatarPath, state.profile.coverPath].compactMap(\.self)
      let urls = paths.isEmpty ? [:] : (try? await PostRequest().getAvatarURLs(paths)) ?? [:]
      state.avatarURL = state.profile.avatarPath.flatMap { urls[$0] }
      state.coverURL = state.profile.coverPath.flatMap { urls[$0] }
      state.hasError = false
    }
    catch
    {
      guard !Task.isCancelled else { return }
      state.hasError = true
    }
    
    state.isLoading = false
  }
  
  /// Para empezar a hablar hay que seguir a la otra persona, salvo que ya haya escrito ella.
  func message()
  {
    guard state.isFollowing != true, MessageManager.shared.conversation(with: state.profile.id) == nil else { return openChat(state.account) }
    showAlert(.confirm(.followToChatTitle, message: .followToChatInfo, accept: .followAndWrite) { self.toggleFollow(opensChat: true) })
  }
  
  func showOptions()
  {
    showOptions(state.account) { Task { await self.load() } }
  }
  
  func unblock()
  {
    unblock(state.account)
  }
  
  func openFollows(_ kind: FollowKind)
  {
    openFollows(state.profile.id, kind)
  }
  
  func toggleFollow()
  {
    toggleFollow(opensChat: false)
  }
  
  private func toggleFollow(opensChat: Bool)
  {
    guard let wasFollowing = state.isFollowing, !state.isUpdatingFollow else { return }
    state.isUpdatingFollow = true
    
    Task
    {
      defer { state.isUpdatingFollow = false }
      
      do
      {
        if wasFollowing { try await request.unfollowUser(state.profile.id) }
        else { try await request.followUser(state.profile.id) }
        state.isFollowing = !wasFollowing
        if opensChat { openChat(state.account) }
        state.counts = try? await request.getCounts(state.profile.id)
      }
      catch
      {
        showError(error, title: .thatDidntWork)
      }
    }
  }
}

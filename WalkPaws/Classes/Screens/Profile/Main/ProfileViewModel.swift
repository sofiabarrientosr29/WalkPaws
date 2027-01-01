import Combine
import UIKit

class ProfileViewModel: BaseViewModel
{
  @Published var state = ProfileState()
  
  let request = ProfileRequest()
  private var avatarPath: String?
  private var coverPath: String?
  
  
  // MARK: - Methods
  func load() async
  {
    do
    {
      async let profile = request.getMyProfile()
      async let walks = WalkRequest().getCompletedWalks()
      async let donations = PointsRequest().getDonations()
      
      let result = try await (profile, walks, donations)
      
      state.profile = result.0
      state.walks = result.1
      state.donations = result.2
      state.hasError = false
      
      // Si esto falla, el resto del perfil se ve igual.
      async let favorites = try? DogRequest().getFavorites()
      async let counts = try? request.getCounts(result.0.id)
      if let list = await favorites { state.favorites = list }
      if let value = await counts { state.counts = value }
      state.isAdmin = (try? await AccountRequest().isAdmin()) ?? false
      
      await loadAvatar()
      await loadCover()
    }
    catch
    {
      guard !Task.isCancelled else { return }
      state.hasError = true
    }
    
    state.hasLoaded = true
  }
  
  /// El interruptor cambia al momento y vuelve atrás si no se pudo guardar.
  func setWalksPublic(_ isPublic: Bool)
  {
    state.walksPublic = isPublic
    
    Task
    {
      defer { state.walksPublic = nil }
      
      do
      {
        try await request.setWalksPublic(isPublic)
        state.profile = try await request.getMyProfile()
      }
      catch
      {
        showError(error, title: .couldntSave)
      }
    }
  }
  
  /// Solo se descarga cuando cambia.
  private func loadAvatar() async
  {
    guard let path = state.profile?.avatarPath else
    {
      state.avatar = nil
      avatarPath = nil
      return
    }
    
    guard path != avatarPath, let data = try? await request.getAvatar(path) else { return }
    
    state.avatar = UIImage(data: data)
    avatarPath = path
  }
  
  private func loadCover() async
  {
    guard let path = state.profile?.coverPath else
    {
      state.coverURL = nil
      coverPath = nil
      return
    }
    
    guard path != coverPath, let url = try? await PostRequest().getAvatarURLs([path])[path] else { return }
    
    state.coverURL = url
    coverPath = path
  }
  
  func edit()
  {
    guard let profile = state.profile else { return }
    push(EditProfileScreen(profile: profile, avatar: state.avatar, coverURL: state.coverURL, onSave: load))
  }
  
  func openWalk(_ walk: Walk)
  {
    push(WalkDetailScreen(walk: walk))
  }
  
  func openFollows(_ kind: FollowKind)
  {
    guard let profile = state.profile else { return }
    openFollows(profile.id, kind)
  }
  
  func openReports()
  {
    push(ReportsScreen())
  }
}

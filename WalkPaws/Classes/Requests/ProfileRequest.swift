import Foundation
import Supabase

class ProfileRequest: Request
{
  static let path = "profiles"
  static let avatars = "avatars"
  
  
  // MARK: - Methods
  func getMyProfile() async throws -> Profile
  {
    let userId = try await getUserId()

    let params = try await getObject(client
      .from(Self.path)
      .select()
      .eq("id", value: userId.uuidString)
      .single())

    return Profile.mapping(params)
  }

  // MARK: - Edit
  enum PhotoChange
  {
    case none
    case new(Data)
    case remove
  }

  func updateMyProfile(_ profile: Profile, firstName: String, lastName: String, phone: String?, city: String?, bio: String?, avatar: PhotoChange, cover: PhotoChange) async throws
  {
    let old = [profile.avatarPath, profile.coverPath]
    var new: [String?] = []

    do
    {
      new.append(try await savePhoto(avatar, old: profile.avatarPath, userId: profile.id))
      new.append(try await savePhoto(cover, old: profile.coverPath, userId: profile.id))

      var values: [String: AnyJSON] = [
        "first_name": .string(firstName),
        "last_name": .string(lastName),
        "phone": phone.map(AnyJSON.string) ?? .null,
        "city": city.map(AnyJSON.string) ?? .null,
        "bio": bio.map(AnyJSON.string) ?? .null,
        "avatar_path": new[0].map(AnyJSON.string) ?? .null,
        "updated_at": .string(Date.now.ISO8601Format())
      ]
      if new[1] != profile.coverPath { values["cover_path"] = new[1].map(AnyJSON.string) ?? .null }

      _ = try await getObject(client
        .from(Self.path)
        .update(values)
        .eq("id", value: profile.id.uuidString)
        .select()
        .single())
    }
    catch
    {
      // Las fotos recién subidas se quedarían sueltas.
      await removePhotos(new.filter { !old.contains($0) })
      throw error
    }

    // Las anteriores ya no se usan.
    await removePhotos(old.filter { !new.contains($0) })
  }

  /// Sube la foto si es nueva y devuelve dónde queda.
  private func savePhoto(_ change: PhotoChange, old: String?, userId: UUID) async throws -> String?
  {
    switch change
    {
    case .none: return old
    case .remove: return nil
    case .new(let jpeg):
      // Supabase solo deja escribir en la carpeta que lleva el id del usuario, en minúsculas.
      let path = "\(userId.uuidString)/\(UUID().uuidString).jpg".lowercased()
      try await upload(jpeg, to: path, bucket: Self.avatars, contentType: "image/jpeg")
      return path
    }
  }

  private func removePhotos(_ paths: [String?]) async
  {
    let paths = paths.compactMap(\.self)
    if !paths.isEmpty { await removeFiles(paths, bucket: Self.avatars) }
  }

  /// Los paseos son privados mientras no se active.
  func setWalksPublic(_ isPublic: Bool) async throws
  {
    let userId = try await getUserId()

    _ = try await getObject(client
      .from(Self.path)
      .update(["walks_public": isPublic])
      .eq("id", value: userId.uuidString)
      .select()
      .single())
  }

  func getAvatar(_ path: String) async throws -> Data
  {
    try await makeRequest { try await client.storage.from(Self.avatars).download(path: path) }
  }

  // MARK: - Other users
  // `public_profiles` es una vista con solo el nombre y la foto de cada usuario.
  func getProfiles() async throws -> [PublicProfile]
  {
    let params = try await getArray(client
      .from("public_profiles")
      .select()
      .order("first_name"))

    return PublicProfile.mappingArray(params)
  }

  func searchProfiles(_ text: String) async throws -> [PublicProfile]
  {
    // Estos caracteres tienen significado propio dentro del filtro `or` y lo romperían.
    let text = text.filter { !#",()"\%*"#.contains($0) }

    let params = try await getArray(client
      .from("public_profiles")
      .select()
      .or("first_name.ilike.%\(text)%,last_name.ilike.%\(text)%")
      .order("first_name"))

    return PublicProfile.mappingArray(params)
  }

  func getProfiles(_ ids: [UUID]) async throws -> [PublicProfile]
  {
    guard !ids.isEmpty else { return [] }

    let params = try await getArray(client
      .from("public_profiles")
      .select()
      .in("id", values: ids.map(\.uuidString)))

    return PublicProfile.mappingArray(params)
  }

  // MARK: - Follows
  func getCounts(_ userId: UUID) async throws -> FollowTotals
  {
    FollowTotals.mapping(try await getObject(client.rpc("get_profile_totals", params: ["p_user_id": userId.uuidString]).single()))
  }

  func getFollowingIds() async throws -> Set<UUID>
  {
    let userId = try await getUserId()

    let params = try await getArray(client
      .from("user_follows")
      .select("follower_id, following_id")
      .eq("follower_id", value: userId.uuidString))
    
    let follows = ProfileFollow.mappingArray(params)

    return Set(follows.map { $0.followingId })
  }

  func followUser(_ profileId: UUID) async throws
  {
    let userId = try await getUserId()

    try await makeRequest(client
      .from("user_follows")
      .insert([
        "follower_id": userId.uuidString,
        "following_id": profileId.uuidString
      ]))
  }

  func unfollowUser(_ profileId: UUID) async throws
  {
    let userId = try await getUserId()

    try await makeRequest(client
      .from("user_follows")
      .delete()
      .eq("follower_id", value: userId.uuidString)
      .eq("following_id", value: profileId.uuidString))
  }
}

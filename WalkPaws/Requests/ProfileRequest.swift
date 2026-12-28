import Foundation
import Supabase

class ProfileRequest
{
    static let shared = ProfileRequest()
    private let client = SupabaseManager.shared.client

    func getMyProfile() async throws -> Profile
    {
        let userId = try await client.auth.user().id

        return try await client
            .from("profiles")
            .select()
            .eq("id", value: userId.uuidString)
            .single()
            .execute()
            .value
    }

    // MARK: - Edit
    enum AvatarChange
    {
        case none
        case new(Data)
        case remove
    }

    func updateMyProfile(_ profile: Profile, firstName: String, lastName: String, phone: String?, city: String?, bio: String?, avatar: AvatarChange) async throws
    {
        let bucket = client.storage.from("avatars")
        var path = profile.avatar_path

        switch avatar
        {
        case .none: break
        case .remove: path = nil
        case .new(let jpeg):
            // Supabase solo deja escribir en la carpeta que lleva el id del usuario, en minúsculas.
            let newPath = "\(profile.id.uuidString)/\(UUID().uuidString).jpg".lowercased()
            try await bucket.upload(newPath, data: jpeg, options: FileOptions(contentType: "image/jpeg"))
            path = newPath
        }

        do
        {
            let _: Profile = try await client
                .from("profiles")
                .update([
                    "first_name": AnyJSON.string(firstName),
                    "last_name": .string(lastName),
                    "phone": phone.map(AnyJSON.string) ?? .null,
                    "city": city.map(AnyJSON.string) ?? .null,
                    "bio": bio.map(AnyJSON.string) ?? .null,
                    "avatar_path": path.map(AnyJSON.string) ?? .null,
                    "updated_at": .string(Date.now.ISO8601Format())
                ])
                .eq("id", value: profile.id.uuidString)
                .select()
                .single()
                .execute()
                .value
        }
        catch
        {
            if let path, path != profile.avatar_path { _ = try? await bucket.remove(paths: [path]) }
            throw error
        }

        // La foto anterior ya no se usa.
        if let old = profile.avatar_path, old != path { _ = try? await bucket.remove(paths: [old]) }
    }

    /// Los paseos son privados mientras no se active.
    func setWalksPublic(_ isPublic: Bool) async throws
    {
        let userId = try await client.auth.user().id

        let _: Profile = try await client
            .from("profiles")
            .update(["walks_public": isPublic])
            .eq("id", value: userId.uuidString)
            .select()
            .single()
            .execute()
            .value
    }

    func getAvatar(_ path: String) async throws -> Data
    {
        try await client.storage.from("avatars").download(path: path)
    }

    // MARK: - Other users
    // `public_profiles` es una vista con solo el nombre y la foto de cada usuario.
    func getProfiles() async throws -> [PublicProfile]
    {
        try await client
            .from("public_profiles")
            .select()
            .order("first_name")
            .execute()
            .value
    }

    func searchProfiles(_ text: String) async throws -> [PublicProfile]
    {
        // Estos caracteres tienen significado propio dentro del filtro `or` y lo romperían.
        let text = text.filter { !#",()"\%*"#.contains($0) }

        return try await client
            .from("public_profiles")
            .select()
            .or("first_name.ilike.%\(text)%,last_name.ilike.%\(text)%")
            .order("first_name")
            .execute()
            .value
    }

    func getProfiles(_ ids: [UUID]) async throws -> [PublicProfile]
    {
        guard !ids.isEmpty else { return [] }

        return try await client
            .from("public_profiles")
            .select()
            .in("id", values: ids.map(\.uuidString))
            .execute()
            .value
    }

    // MARK: - Follows
    nonisolated struct Counts: Decodable
    {
        let followers: Int
        let following: Int
    }

    func getCounts(_ userId: UUID) async throws -> Counts
    {
        try await client.rpc("get_follow_counts", params: ["p_user_id": userId.uuidString]).single().execute().value
    }

    /// Solo los propios: de los demás se ve el número, no la lista.
    func getFollowers() async throws -> [PublicProfile]
    {
        try await client.rpc("get_my_followers").execute().value
    }

    func getFollowingIds() async throws -> Set<UUID>
    {
        let userId = try await client.auth.user().id

        let follows: [ProfileFollow] = try await client
            .from("user_follows")
            .select("follower_id, following_id")
            .eq("follower_id", value: userId.uuidString)
            .execute()
            .value

        return Set(follows.map { $0.following_id })
    }

    func followUser(_ profileId: UUID) async throws
    {
        let userId = try await client.auth.user().id

        try await client
            .from("user_follows")
            .insert([
                "follower_id": userId.uuidString,
                "following_id": profileId.uuidString
            ])
            .execute()
    }

    func unfollowUser(_ profileId: UUID) async throws
    {
        let userId = try await client.auth.user().id

        try await client
            .from("user_follows")
            .delete()
            .eq("follower_id", value: userId.uuidString)
            .eq("following_id", value: profileId.uuidString)
            .execute()
    }
}

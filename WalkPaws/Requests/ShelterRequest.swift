import Foundation
import Supabase

class ShelterRequest
{
    static let shared = ShelterRequest()

    private let client = SupabaseManager.shared.client

    // MARK: - Shelters
    func getShelters() async throws -> [Shelter]
    {
        let shelters: [Shelter] = try await client
            .from("shelters")
            .select()
            .order("name")
            .execute()
            .value

        return try await configureFollowing(shelters)
    }

    func searchShelters(_ text: String) async throws -> [Shelter]
    {
        let shelters: [Shelter] = try await client
            .from("shelters")
            .select()
            .ilike("name", pattern: "%\(text)%")
            .order("name")
            .execute()
            .value

        return try await configureFollowing(shelters)
    }

    /// Refugios a partir de su cuenta, para saber quién publica o comenta.
    func getShelters(profileIds: [UUID]) async throws -> [Shelter]
    {
        guard !profileIds.isEmpty else { return [] }
        
        let shelters: [Shelter] = try await client
            .from("shelters")
            .select()
            .in("profile_id", values: profileIds.map(\.uuidString))
            .execute()
            .value
        
        return try await configureFollowing(shelters)
    }
    
    // MARK: - Reviews
    private func getRatings() async throws -> [ShelterRating]
    {
        try await client
            .from("shelter_reviews")
            .select("shelter_id, rating")
            .execute()
            .value
    }

    // MARK: - Follows
    func followShelter(_ shelterId: UUID) async throws
    {
        let userId = try await client.auth.user().id

        try await client
            .from("shelter_follows")
            .insert([
                "user_id": userId.uuidString,
                "shelter_id": shelterId.uuidString
            ])
            .execute()
    }

    func unfollowShelter(_ shelterId: UUID) async throws
    {
        let userId = try await client.auth.user().id

        try await client
            .from("shelter_follows")
            .delete()
            .eq("user_id", value: userId.uuidString)
            .eq("shelter_id", value: shelterId.uuidString)
            .execute()
    }

    // MARK: - Following Status
    private func configureFollowing(_ shelters: [Shelter]) async throws -> [Shelter]
    {
        let userId = try await client.auth.user().id

        let follows: [ShelterFollow] = try await client
            .from("shelter_follows")
            .select("user_id, shelter_id")
            .eq("user_id", value: userId.uuidString)
            .execute()
            .value

        // Si fallan las reseñas, los refugios se muestran igualmente.
        let ratings = Dictionary(grouping: (try? await getRatings()) ?? [], by: \.shelter_id)

        let followedIds = Set(follows.map { $0.shelter_id })

        return shelters.map
        {
            shelter in

            var shelter = shelter
            shelter.is_following = followedIds.contains(shelter.id)

            if let values = ratings[shelter.id]?.map(\.rating), !values.isEmpty
            {
                shelter.average_rating = values.reduce(0, +) / Double(values.count)
                shelter.reviews_count = values.count
            }

            return shelter
        }
    }
}

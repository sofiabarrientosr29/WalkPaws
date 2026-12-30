import Foundation
import Supabase

class ShelterRequest: Request
{
    static let path = "shelters"
    
    
    // MARK: - Methods
    // MARK: - Shelters
    func getShelters() async throws -> [Shelter]
    {
        let params = try await getArray(client
            .from(Self.path)
            .select()
            .order("name"))
        
        let shelters = Shelter.mappingArray(params)

        return try await configureFollowing(shelters)
    }

    func searchShelters(_ text: String) async throws -> [Shelter]
    {
        let params = try await getArray(client
            .from(Self.path)
            .select()
            .ilike("name", pattern: "%\(text)%")
            .order("name"))
        
        let shelters = Shelter.mappingArray(params)

        return try await configureFollowing(shelters)
    }

    /// Refugios a partir de su cuenta, para saber quién publica o comenta.
    func getShelters(profileIds: [UUID]) async throws -> [Shelter]
    {
        guard !profileIds.isEmpty else { return [] }
        
        let params = try await getArray(client
            .from(Self.path)
            .select()
            .in("profile_id", values: profileIds.map(\.uuidString)))
        
        let shelters = Shelter.mappingArray(params)
        
        return try await configureFollowing(shelters)
    }
    
    // MARK: - Reviews
    private func getRatings() async throws -> [ShelterRating]
    {
        let params = try await getArray(client
            .from("shelter_reviews")
            .select("shelter_id, rating"))
        
        return ShelterRating.mappingArray(params)
    }

    // MARK: - Follows
    func followShelter(_ shelterId: UUID) async throws
    {
        let userId = try await getUserId()

        try await makeRequest(client
            .from("shelter_follows")
            .insert([
                "user_id": userId.uuidString,
                "shelter_id": shelterId.uuidString
            ]))
    }

    func unfollowShelter(_ shelterId: UUID) async throws
    {
        let userId = try await getUserId()

        try await makeRequest(client
            .from("shelter_follows")
            .delete()
            .eq("user_id", value: userId.uuidString)
            .eq("shelter_id", value: shelterId.uuidString))
    }

    func getFollowers(_ shelterId: UUID) async throws -> Int
    {
        try await getValue(client.rpc("get_shelter_followers", params: ["p_shelter_id": shelterId.uuidString]))
    }

    // MARK: - Following Status
    private func configureFollowing(_ shelters: [Shelter]) async throws -> [Shelter]
    {
        let userId = try await getUserId()

        let params = try await getArray(client
            .from("shelter_follows")
            .select("user_id, shelter_id")
            .eq("user_id", value: userId.uuidString))
        
        let follows = ShelterFollow.mappingArray(params)

        // Si fallan las reseñas, los refugios se muestran igualmente.
        let ratings = Dictionary(grouping: (try? await getRatings()) ?? [], by: \.shelterId)

        let followedIds = Set(follows.map { $0.shelterId })

        return shelters.map
        {
            shelter in

            var shelter = shelter
            shelter.isFollowing = followedIds.contains(shelter.id)

            if let values = ratings[shelter.id]?.map(\.rating), !values.isEmpty
            {
                shelter.averageRating = values.reduce(0, +) / Double(values.count)
                shelter.reviewsCount = values.count
            }

            return shelter
        }
    }
}

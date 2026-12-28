import Foundation
import Supabase

/// Las reseñas de refugios y de perros funcionan igual: solo cambia la tabla.
class ReviewRequest
{
    enum Subject
    {
        case shelter(UUID)
        case dog(UUID)
        
        fileprivate var table: String
        {
            switch self
            {
            case .shelter: "shelter_reviews"
            case .dog: "dog_reviews"
            }
        }
        
        fileprivate var column: String
        {
            switch self
            {
            case .shelter: "shelter_id"
            case .dog: "dog_id"
            }
        }
        
        fileprivate var id: UUID
        {
            switch self
            {
            case .shelter(let id), .dog(let id): id
            }
        }
    }
    
    static let shared = ReviewRequest()
    private let client = SupabaseManager.shared.client
    
    func getReviews(_ subject: Subject) async throws -> [Review]
    {
        try await client
            .from(subject.table)
            .select("id, user_id, rating, comment, created_at")
            .eq(subject.column, value: subject.id.uuidString)
            .order("created_at", ascending: false)
            .execute()
            .value
    }
    
    /// Todas las reseñas de una persona, de perros y de refugios.
    func getReviews(by userId: UUID) async throws -> [UserReview]
    {
        async let shelters: [UserReview] = client
            .from("shelter_reviews")
            .select("id, rating, comment, created_at, shelter:shelters(*)")
            .eq("user_id", value: userId.uuidString)
            .execute()
            .value
        
        async let dogs: [UserReview] = client
            .from("dog_reviews")
            .select("id, rating, comment, created_at, dog:dogs(*)")
            .eq("user_id", value: userId.uuidString)
            .execute()
            .value
        
        return try await (shelters + dogs).sorted { ($0.created_at ?? .distantPast) > ($1.created_at ?? .distantPast) }
    }
    
    /// Cada persona tiene una sola reseña de cada uno: si ya existe, se actualiza.
    func saveReview(_ subject: Subject, rating: Int, comment: String?) async throws
    {
        let userId = try await client.auth.user().id
        
        let values: [String: AnyJSON] = [
            subject.column: .string(subject.id.uuidString),
            "user_id": .string(userId.uuidString),
            "rating": .integer(rating),
            "comment": comment.map { .string($0) } ?? .null
        ]
        
        try await client
            .from(subject.table)
            .upsert(values, onConflict: "user_id,\(subject.column)")
            .execute()
    }
    
    func deleteReview(_ subject: Subject) async throws
    {
        let userId = try await client.auth.user().id
        
        try await client
            .from(subject.table)
            .delete()
            .eq("user_id", value: userId.uuidString)
            .eq(subject.column, value: subject.id.uuidString)
            .execute()
    }
}

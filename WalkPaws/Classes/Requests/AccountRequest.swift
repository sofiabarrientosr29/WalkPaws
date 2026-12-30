import Foundation
import Supabase

/// Cuentas de cualquier tipo: quiénes son, a quién siguen, bloqueos y reportes.
class AccountRequest: Request
{
    // MARK: - Methods
    /// En el mismo orden. Quien no está entre las personas es un refugio.
    func getAccounts(_ ids: [UUID]) async throws -> [Account]
    {
        guard !ids.isEmpty else { return [] }
        
        let profiles = try await ProfileRequest().getProfiles(ids)
        let others = Set(ids).subtracting(profiles.map(\.id))
        async let shelters = ShelterRequest().getShelters(profileIds: Array(others))
        async let avatars = try? PostRequest().getAvatarURLs(profiles.compactMap(\.avatarPath))
        
        let urls = await avatars ?? [:]
        let list = profiles.map { profile in Account(id: profile.id, author: .user(profile), avatarURL: profile.avatarPath.flatMap { urls[$0] }) } + (try await shelters.map(Account.shelter))
        let accounts = Dictionary(list.map { ($0.id, $0) }) { $1 }
        
        return ids.compactMap { accounts[$0] }
    }
    
    // MARK: - Follows
    func getFollowIds(_ userId: UUID, kind: FollowKind) async throws -> [UUID]
    {
        if kind == .blocked { return try await getBlockedIds() }
        
        let params = try await getArray(client.rpc("get_follow_list", params: ["p_user_id": userId.uuidString, "p_kind": kind.rawValue]))
        return params.compactMap { UUID($0["user_id"] as? String) }
    }
    
    // MARK: - Blocks
    func getBlockedIds() async throws -> [UUID]
    {
        let params = try await getArray(client.from("user_blocks").select("blocked_id").order("created_at", ascending: false))
        return params.compactMap { UUID($0["blocked_id"] as? String) }
    }
    
    /// Al bloquear, las dos cuentas dejan de seguirse.
    func setBlock(_ isBlocked: Bool, userId: UUID) async throws
    {
        try await makeRequest(client.rpc("set_block", params: ["p_user_id": AnyJSON.string(userId.uuidString), "p_blocked": .bool(isBlocked)]))
    }
    
    // MARK: - Reports
    func report(_ userId: UUID, reason: ReportReason, details: String) async throws
    {
        try await makeRequest(client.rpc("report_user", params: ["p_user_id": userId.uuidString, "p_reason": reason.rawValue, "p_details": details]))
    }
    
    func isAdmin() async throws -> Bool
    {
        try await getValue(client.rpc("is_admin"))
    }
    
    /// Solo devuelve algo a los administradores.
    func getReports() async throws -> [UserReport]
    {
        UserReport.mappingArray(try await getArray(client.from("user_reports").select().order("created_at", ascending: false).limit(200)))
    }
    
    func review(_ reportId: UUID, status: ReportStatus) async throws
    {
        try await makeRequest(client.rpc("review_report", params: ["p_id": reportId.uuidString, "p_status": status.rawValue]))
    }
}

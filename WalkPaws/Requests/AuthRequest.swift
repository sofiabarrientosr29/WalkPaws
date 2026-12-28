//
//  AuthRequest.swift
//  WalkPaws
//
//  Created by Sofia Barrientos Raszkowska on 27/6/26.
//

import Foundation
import Supabase

private nonisolated struct AccountRow: Decodable
{
    let role: String
}

class AuthRequest
{
    static let shared = AuthRequest()
    
    func hasSession() async -> Bool
    {
        do
        {
            _ = try await SupabaseManager.shared.client.auth.session
            return true
        }
        catch
        {
            return false
        }
    }
    
    func currentUserId() async throws -> UUID
    {
        try await SupabaseManager.shared.client.auth.user().id
    }
    
    // MARK: - Account kind
    enum AccountKind: String
    {
        case user, shelter, applicant
    }
    
    /// El tipo real lo decide Supabase (`role`). "Quiere ser refugio" solo sirve para mostrar su solicitud.
    /// Sin conexión se usa el último conocido.
    func accountKind() async -> AccountKind
    {
        let client = SupabaseManager.shared.client
        guard let user = client.auth.currentUser else { return .user }
        
        let key = "account_kind_\(user.id.uuidString)"
        
        do
        {
            let row: AccountRow = try await client.from("profiles").select("role").eq("id", value: user.id.uuidString).single().execute().value
            
            let kind: AccountKind = if row.role == "shelter" { .shelter }
            else if user.userMetadata["account_type"]?.stringValue == "shelter" { .applicant }
            else { .user }
            
            UserDefaults.standard.set(kind.rawValue, forKey: key)
            return kind
        }
        catch
        {
            print("ERROR ACCOUNT KIND:", error)
            return UserDefaults.standard.string(forKey: key).flatMap(AccountKind.init) ?? .user
        }
    }
    
    /// Para quien se registró como refugio por error.
    func becomeUser() async throws
    {
        try await SupabaseManager.shared.client.auth.update(user: UserAttributes(data: ["account_type": "user"]))
    }
    
    /// Devuelve si ya puede usar la app o si antes tiene que confirmar el email.
    func register(firstName: String, lastName: String, email: String, phone: String, password: String, asShelter: Bool) async throws -> Bool
    {
        let response = try await SupabaseManager.shared.client.auth.signUp(
            email: email,
            password: password,
            data: [
                "first_name": .string(firstName),
                "last_name": .string(lastName),
                "phone": .string(phone),
                "account_type": .string(asShelter ? "shelter" : "user")
            ]
        )
        
        return response.session != nil
    }
    
    func login(email: String, password: String) async throws
    {
        try await SupabaseManager.shared.client.auth.signIn(email: email, password: password)
    }
    
    func logout() async throws
    {
        try await SupabaseManager.shared.client.auth.signOut(scope: .local) // Solo en este móvil.
    }
    
    func sendRecoveryCode(email: String) async throws
    {
        try await SupabaseManager.shared.client.functions.invoke("send-recovery-code", options: FunctionInvokeOptions( body: ["email": email.lowercased()]))
    }
    
    func verifyRecoveryCode(email: String, code: String) async throws
    {
        try await SupabaseManager.shared.client.functions.invoke("verify-recovery-code", options: FunctionInvokeOptions(
            body: [
                "email": email.lowercased(),
                "code": code
            ])
        )
    }
    
    func changePassword(email: String, newPassword: String) async throws
    {
        try await SupabaseManager.shared.client.functions.invoke("change-password", options: FunctionInvokeOptions(
            body: [
                "email": email.lowercased(),
                "password": newPassword
            ])
        )
    }
}

//
//  AuthRequest.swift
//  WalkPaws
//
//  Created by Sofia Barrientos Raszkowska on 27/6/26.
//

import Foundation
import Supabase

class AuthRequest: Request
{
    func hasSession() async -> Bool
    {
        (try? await client.auth.session) != nil
    }
    
    // MARK: - Account kind
    /// El tipo real lo decide Supabase (`role`). "Quiere ser refugio" solo sirve para mostrar su solicitud.
    /// Sin conexión se usa el último conocido.
    func getUserType() async -> UserType
    {
        guard let user = client.auth.currentUser else { return .walker }
        
        let key = Keys.accountKind(user.id)
        
        do
        {
            let params = try await getObject(client.from("profiles").select("role").eq("id", value: user.id.uuidString).single())
            
            let type: UserType = if params["role"] as? String == "shelter" { .shelter }
            else if user.userMetadata["account_type"]?.stringValue == "shelter" { .applicant }
            else { .walker }
            
            UserDefaults.standard.set(type.id, forKey: key)
            return type
        }
        catch
        {
            return UserType.from(UserDefaults.standard.string(forKey: key))
        }
    }
    
    /// Para quien se registró como refugio por error.
    func becomeUser() async throws
    {
        try await makeRequest { try await client.auth.update(user: UserAttributes(data: ["account_type": "user"])) }
    }
    
    /// Devuelve si ya puede usar la app o si antes tiene que confirmar el email.
    func register(firstName: String, lastName: String, email: String, phone: String, password: String, asShelter: Bool) async throws -> Bool
    {
        try await makeRequest
        {
            try await client.auth.signUp(
                email: email,
                password: password,
                data: [
                    "first_name": .string(firstName),
                    "last_name": .string(lastName),
                    "phone": .string(phone),
                    "account_type": .string(asShelter ? "shelter" : "user")
                ]
            )
            .session != nil
        }
    }
    
    func login(email: String, password: String) async throws
    {
        try await makeRequest { try await client.auth.signIn(email: email, password: password) }
    }
    
    /// Solo en este móvil.
    func logout() async throws
    {
        try await makeRequest { try await client.auth.signOut(scope: .local) }
    }
    
    // MARK: - Recover password
    func sendRecoveryCode(email: String) async throws
    {
        try await invoke("send-recovery-code", ["email": email.lowercased()])
    }
    
    func verifyRecoveryCode(email: String, code: String) async throws
    {
        try await invoke("verify-recovery-code", ["email": email.lowercased(), "code": code])
    }
    
    func changePassword(email: String, newPassword: String) async throws
    {
        try await invoke("change-password", ["email": email.lowercased(), "password": newPassword])
    }
    
    private func invoke(_ function: String, _ body: [String: String]) async throws
    {
        try await makeRequest { try await client.functions.invoke(function, options: FunctionInvokeOptions(body: body)) }
    }
}

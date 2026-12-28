//
//  Profile.swift
//  WalkPaws
//
//  Created by Sofia Barrientos Raszkowska on 22/6/26.
//

import Foundation

nonisolated struct Profile: Codable, Identifiable
{
    let id: UUID
    let first_name: String
    let last_name: String
    let email: String
    let phone: String?
    let role: String
    let created_at: Date?
    let updated_at: Date?
    let avatar_path: String?
    let walks_public: Bool
    let bio: String?
    let city: String?
    
    var name: String
    {
        "\(first_name) \(last_name)"
    }
}

//
//  ProfileFollow.swift
//  WalkPaws
//
//  Created by Sofia Barrientos Raszkowska on 08/11/2026.
//

import Foundation

nonisolated struct ProfileFollow: Decodable
{
    let follower_id: UUID
    let following_id: UUID
}

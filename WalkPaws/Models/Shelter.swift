//
//  Shelter.swift
//  WalkPaws
//
//  Created by Sofia Barrientos Raszkowska on 15/09/2026.
//

import Foundation

nonisolated struct Shelter: Codable, Identifiable
{
    let id: UUID
    let profile_id: UUID
    let name: String
    let description: String?
    let address: String
    let city: String
    let latitude: Double?
    let longitude: Double?
    let profile_image_url: String?
    let banner_image_url: String?
    let phone: String?
    var dogs_count: Int?
    let created_at: Date?
    
    // Se calculan en la app, no son columnas de la tabla.
    var average_rating: Double?
    var reviews_count: Int?
    var is_following: Bool?
    
    var directionsURL: URL?
    {
        var components = URLComponents(string: "https://maps.apple.com/")
        components?.queryItems = [URLQueryItem(name: "daddr", value: "\(address), \(city)")]
        return components?.url
    }
}

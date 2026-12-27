//
//  ContainerSection.swift
//  WalkPaws
//
//  Created by Sofia Barrientos Raszkowska on 13/09/2026.
//

import UIKit

struct FooterSection
{
    let id: Int
    let title: String
    let iconOn: String
    let iconOff: String
    let controller: (() -> UIViewController)?
    
    // MARK: - All Cases
    static let all: [FooterSection] = [.home, .search, .walk, .news, .profile]
    
    // MARK: - Cases
    static let home = FooterSection(id: 0, title: "Inicio", iconOn: "icn_home", iconOff: "icn_home_off", controller: { HomeController.fromNib() })
    static let search = FooterSection(id: 1, title: "Buscar", iconOn: "icn_search", iconOff: "icn_search_off", controller: nil)
    static let walk = FooterSection(id: 2, title: "Pasear", iconOn: "icn_dog", iconOff: "icn_dog_off", controller: nil)
    static let news = FooterSection(id: 3, title: "Social", iconOn: "icn_image", iconOff: "icn_image_off", controller: nil)
    static let profile = FooterSection(id: 4, title: "Perfil", iconOn: "icn_profile", iconOff: "icn_profile_off", controller: nil)
}

//
//  FooterView.swift
//  WalkPaws
//
//  Created by Sofia Barrientos Raszkowska on 13/09/2026.
//

import UIKit

class FooterView: UIView
{
    @IBOutlet weak var imageHome: UIImageView!
    @IBOutlet weak var labelHome: UILabel!
    
    @IBOutlet weak var imageSearch: UIImageView!
    @IBOutlet weak var labelSearch: UILabel!
    
    @IBOutlet weak var imageWalk: UIImageView!
    @IBOutlet weak var labelWalk: UILabel!
    
    @IBOutlet weak var imageImage: UIImageView!
    @IBOutlet weak var labelImage: UILabel!
    
    @IBOutlet weak var imageUser: UIImageView!
    @IBOutlet weak var labelUser: UILabel!
    
    
    func configure(_ selectedSection: FooterSection)
    {
        configure(section: .home, imageView: imageHome, label: labelHome, selectedSection: selectedSection)
        configure(section: .search, imageView: imageSearch, label: labelSearch, selectedSection: selectedSection)
        configure(section: .walk, imageView: imageWalk, label: labelWalk, selectedSection: selectedSection)
        configure(section: .news, imageView: imageImage, label: labelImage, selectedSection: selectedSection)
        
        configure(section: .profile, imageView: imageUser, label: labelUser, selectedSection: selectedSection)
    }
    
    
    private func configure(section: FooterSection, imageView: UIImageView, label: UILabel, selectedSection: FooterSection)
    {
        let isSelected = section.id == selectedSection.id
        
        imageView.image = UIImage(named: isSelected ? section.iconOn : section.iconOff)
    
        label.text = section.title
        label.font = Fonts.Manrope.bold(12)
        label.textColor = isSelected ? Colors.darkGreen : Colors.lightGreenFooter
    }
}

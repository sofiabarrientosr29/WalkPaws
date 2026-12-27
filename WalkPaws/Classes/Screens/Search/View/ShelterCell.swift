//
//  ShelterCell.swift
//  WalkPaws
//
//  Created by Sofia Barrientos Raszkowska on 15/09/2026.
//

import UIKit

class ShelterCell: UITableViewCell
{
    @IBOutlet weak var viewContent: UIView!
    
    @IBOutlet weak var imageShelter: UIImageView!
    @IBOutlet weak var labelName: UILabel!
    @IBOutlet weak var labelLocation: UILabel!
    @IBOutlet weak var labelReview: UILabel!
    @IBOutlet weak var buttonFollow: UIButton!
    @IBOutlet weak var iconStar: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        viewContent.layer.cornerRadius = 15
        viewContent.layer.borderWidth = 1
        viewContent.layer.borderColor = Colors.line.cgColor
        
        imageShelter.layer.cornerRadius = 15
        imageShelter.clipsToBounds = true
        
        labelName.font = Fonts.Manrope.bold(17)
        labelName.textColor = Colors.darkGreen
        
        labelLocation.font = Fonts.Manrope.bold(14)
        labelLocation.textColor = Colors.gray
        
        labelReview.font = Fonts.Manrope.bold(14)
        labelReview.textColor = Colors.black
    }
    
    override func layoutSubviews()
    {
        super.layoutSubviews()
        
        buttonFollow.layer.cornerRadius = buttonFollow.bounds.height / 2
        buttonFollow.clipsToBounds = true
    }
    
    func configure(_ shelter: Shelter)
    {
        labelName.text = shelter.name
        labelLocation.text = shelter.city
            
        configureReview(shelter.average_rating)
        configureFollow(shelter.is_following ?? false)
        configureImage(shelter.profile_image_url)
    }
    
    private func configureReview(_ rating: Double?)
    {
        guard let rating else
        {
            labelReview.text = "Sin reseñas"
            labelReview.font = Fonts.Manrope.bold(12)
            labelReview.textColor = Colors.gray
            
            iconStar.image = UIImage(named: "icn_star_gray")
            
            return
        }

        labelReview.text = String(format: "%.1f", rating)
    }

    private func configureFollow(_ isFollowing: Bool)
    {
        if isFollowing
        {
            buttonFollow.setTitle("Siguiendo", for: .normal)
            buttonFollow.applyStyle(ButtonType.primary)
            buttonFollow.titleLabel?.font = Fonts.Manrope.bold(15)
        }
        else
        {
            buttonFollow.setTitle("Seguir", for: .normal)
            buttonFollow.applyStyle(ButtonType.secondary)
            buttonFollow.titleLabel?.font = Fonts.Manrope.bold(15)
        }
    }
        
    private func configureImage(_ imageURL: String?)
    {
        guard let imageURL, let url = URL(string: imageURL) else
        {
            imageShelter.image = UIImage(named: "img_shelter_placeholder")
            return
        }

        URLSession.shared.dataTask(with: url)
        {
            [weak self] data, _, _ in guard let data, let image = UIImage(data: data)
            else { return }

            DispatchQueue.main.async
            {
                self?.imageShelter.image = image
            }
        }.resume()
    }
}

import SwiftUI

struct RatingLabel: View
{
    let shelter: Shelter
    
    var body: some View
    {
        HStack(spacing: 4)
        {
            Image(shelter.average_rating == nil ? "icn_star_gray" : "icn_star")
                .resizable()
                .scaledToFit()
                .frame(width: 14, height: 14)
                .accessibilityHidden(true)
            
            if let rating = shelter.average_rating
            {
                Text(rating, format: .number.precision(.fractionLength(1)))
                    .font(Fonts.Manrope.bold(14))
                    .foregroundStyle(.black)
                
                Text("(\(shelter.reviews_count ?? 0))")
                    .font(Fonts.Manrope.regular(13))
                    .foregroundStyle(Colors.gray)
            }
            else
            {
                Text("Sin reseñas")
                    .font(Fonts.Manrope.medium(13))
                    .foregroundStyle(Colors.gray)
            }
        }
        .lineLimit(1)
        .fixedSize()
    }
}

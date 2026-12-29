import SwiftUI

struct RatingLabel: View
{
    let shelter: Shelter
    
    var body: some View
    {
        HStack(spacing: 4)
        {
            Image(shelter.averageRating == nil ? "icn_star_gray" : "icn_star")
                .resizable()
                .scaledToFit()
                .frame(width: 14, height: 14)
                .accessibilityHidden(true)
            
            if let rating = shelter.averageRating
            {
                Text(rating, format: .number.precision(.fractionLength(1)))
                    .font(Fonts.Manrope.bold(14))
                    .foregroundStyle(.black)
                
                Text(verbatim: "(\(shelter.reviewsCount ?? 0))")
                    .style(Styles.note)
            }
            else
            {
                Text(.noReviews)
                    .style(Styles.detail3)
            }
        }
        .lineLimit(1)
        .fixedSize()
    }
}

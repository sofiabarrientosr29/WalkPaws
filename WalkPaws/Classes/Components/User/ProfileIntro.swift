import SwiftUI

/// Ciudad y presentación, si las ha escrito.
struct ProfileIntro: View
{
    let city: String?
    let bio: String?
    
    var body: some View
    {
        VStack(spacing: 6)
        {
            if let city
            {
                HStack(spacing: 3)
                {
                    Image("icn_location").resizable().scaledToFit().frame(width: 15, height: 15).accessibilityHidden(true)
                    Text(city).style(Styles.detail2)
                }
            }
            
            if let bio
            {
                Text(bio).style(Styles.text2).multilineTextAlignment(.center)
            }
        }
        .padding(.top, city == nil && bio == nil ? 0 : 6)
        .padding(.horizontal, 10)
    }
}

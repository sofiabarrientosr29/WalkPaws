import SwiftUI

/// Primer paso: a qué refugio voy.
struct WalkStartView: View
{
    @Binding var isScrolled: Bool
    
    @Environment(Router.self) private var router
    
    var body: some View
    {
        ShelterFinder(isScrolled: $isScrolled, onSelect: { router.open($0) })
        {
            VStack(alignment: .leading, spacing: 2)
            {
                Text("¿A quién paseamos hoy?")
                    .font(Fonts.hand(27))
                    .foregroundStyle(Colors.darkGreen)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .accessibilityAddTraits(.isHeader)
                
                Text("Acércate a un refugio y elige a tu compañero")
                    .font(Fonts.Manrope.medium(15))
                    .foregroundStyle(Colors.green)
            }
        }
    }
}

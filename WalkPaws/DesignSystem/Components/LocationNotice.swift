import SwiftUI
import UIKit

/// Aviso cuando falta el permiso de ubicación, con acceso a Ajustes.
struct LocationNotice: View
{
    let message: String
    
    var body: some View
    {
        HStack(spacing: 10)
        {
            Text(message)
                .font(Fonts.Manrope.medium(14))
                .foregroundStyle(Colors.darkGreen)
            
            Spacer(minLength: 0)
            
            if let url = URL(string: UIApplication.openSettingsURLString)
            {
                Link("Ajustes", destination: url)
                    .font(Fonts.Manrope.bold(14))
                    .foregroundStyle(Colors.darkGreen)
                    .underline()
            }
        }
        .padding(14)
        .sketchCard(fill: Colors.softYellow, seed: 15)
    }
}

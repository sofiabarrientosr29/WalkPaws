import SwiftUI
import UIKit

/// Aviso cuando falta el permiso de ubicación, con acceso a Ajustes.
struct LocationNotice: View
{
    let message: LocalizedStringResource
    
    var body: some View
    {
        HStack(spacing: 10)
        {
            Text(message)
                .style(Styles.body2)
            
            Spacer(minLength: 0)
            
            if let url = URL(string: UIApplication.openSettingsURLString)
            {
                Link(.settings, destination: url)
                    .style(Styles.message)
                    .underline()
            }
        }
        .padding(14)
        .sketchCard(fill: Colors.softYellow, seed: 15)
    }
}

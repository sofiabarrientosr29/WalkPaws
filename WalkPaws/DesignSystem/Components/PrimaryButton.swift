import SwiftUI

/// Botón principal a todo el ancho. Muestra un indicador y se bloquea mientras carga.
struct PrimaryButton: View
{
    let title: String
    var isLoading = false
    let action: () -> Void
    
    var body: some View
    {
        Button(action: action)
        {
            Colors.darkGreen
                .aspectRatio(296 / 49, contentMode: .fit)
                .overlay
                {
                    if isLoading
                    {
                        ProgressView().tint(Colors.beis)
                    }
                    else
                    {
                        Text(title)
                            .font(Fonts.Manrope.bold(20))
                            .foregroundStyle(Colors.beis)
                    }
                }
                .clipShape(.rect(cornerRadius: 19))
        }
        .disabled(isLoading)
        .accessibilityLabel(title)
    }
}

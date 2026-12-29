import SwiftUI

/// Botón principal a todo el ancho. Muestra un indicador y se bloquea mientras carga.
struct PrimaryButton: View
{
    let title: LocalizedStringResource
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
                            .font(Fonts.hand(20))
                            .foregroundStyle(Colors.beis)
                    }
                }
                .clipShape(SketchShape(radius: 20, seed: 12))
                .contentShape(.rect)
        }
        .disabled(isLoading)
        .accessibilityLabel(title)
    }
}

import SwiftUI

/// Etiqueta de un filtro: se rellena cuando está activo.
struct SketchChip: View
{
    let title: LocalizedStringResource
    var icon: String?
    let isOn: Bool
    
    var body: some View
    {
        HStack(spacing: 6)
        {
            if let icon { Image(systemName: icon).font(.system(size: 12, weight: .bold)) }
            Text(title).font(Fonts.Manrope.bold(14)).lineLimit(1)
        }
        .foregroundStyle(isOn ? Colors.beis : Colors.darkGreen)
        .padding(.horizontal, 14)
        .frame(height: 38)
        .sketchCard(fill: isOn ? Colors.darkGreen : .white, lineWidth: 1.4, radius: 19, seed: UInt64(title.key.count), offset: isOn ? 0 : 2)
        .contentShape(.capsule)
    }
}

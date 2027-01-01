import SwiftUI

/// Etiqueta de un filtro: se rellena cuando está activo.
struct SketchChip: View
{
  let title: LocalizedStringResource
  var icon: ImageResource?
  let isOn: Bool
  
  var body: some View
  {
    HStack(spacing: 6)
    {
      if let icon { Image(icon).iconSize(16) }
      Text(title).style(Styles.message.color(isOn ? Colors.beis : Colors.darkGreen)).lineLimit(1)
    }
    .foregroundStyle(isOn ? Colors.beis : Colors.darkGreen)
    .padding(.horizontal, 14)
    .frame(height: 38)
    .sketchCard(fill: isOn ? Colors.darkGreen : .white, lineWidth: 1.4, radius: 19, seed: UInt64(title.key.count), offset: isOn ? 0 : 2)
    .contentShape(.capsule)
  }
}


// MARK: - Preview
#Preview
{
  PreviewBox
  {
    SketchChip(title: .dogs, icon: .icnCalendar, isOn: false)
    SketchChip(title: .dogs, isOn: true)
  }
}

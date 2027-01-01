import SwiftUI

/// Botón de un selector: se rellena cuando está elegido.
struct SketchOption: View
{
  let title: LocalizedStringResource
  let icon: Image
  let isSelected: Bool
  let seed: UInt64
  let action: () -> Void
  
  var body: some View
  {
    Button(action: action)
    {
      HStack(spacing: 6)
      {
        icon.resizable().scaledToFit().frame(width: 24, height: 24)
        Text(title).style(Styles.cellTitleSmall).lineLimit(1).minimumScaleFactor(0.7)
      }
      .padding(.horizontal, 6)
      .foregroundStyle(Colors.darkGreen)
      .frame(maxWidth: .infinity)
      .frame(height: 52)
      .sketchCard(fill: isSelected ? Colors.leaf : .clear, stroke: isSelected ? Colors.darkGreen : Colors.lightGreenFooter, lineWidth: isSelected ? 2.2 : 1.4, seed: seed)
      .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .accessibilityAddTraits(isSelected ? .isSelected : [])
  }
}


// MARK: - Preview
#Preview
{
  PreviewBox
  {
    SketchOption(title: .dogs, icon: Image(.icnCalendar), isSelected: true, seed: 3) {}
    SketchOption(title: .shelter, icon: Image(.icnHouse), isSelected: false, seed: 5) {}
  }
}

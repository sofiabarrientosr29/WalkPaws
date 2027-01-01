import SwiftUI

/// Una opción entre varias, con etiquetas que saltan de línea.
struct ChipPicker<Option: Hashable>: View
{
  let options: [Option]
  let title: (Option) -> LocalizedStringResource
  @Binding var selection: Option
  
  var body: some View
  {
    FlowLayout(spacing: 10)
    {
      ForEach(options, id: \.self)
      {
        option in
        Button { selection = option } label: { SketchChip(title: title(option), isOn: selection == option) }
          .buttonStyle(.plain)
          .accessibilityAddTraits(selection == option ? .isSelected : [])
      }
    }
  }
}


// MARK: - Preview
#Preview { PreviewBox { ChipPicker(options: DogSize.allCases, title: \.title, selection: .constant(.medium)) } }

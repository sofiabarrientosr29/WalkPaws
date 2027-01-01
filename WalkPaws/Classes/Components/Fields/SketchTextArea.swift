import SwiftUI

/// Campo de varias líneas con un máximo de letras.
struct SketchTextArea: View
{
  let placeholder: LocalizedStringResource
  @Binding var text: String
  let limit: Int
  let lines: ClosedRange<Int>
  
  var body: some View
  {
    TextField(placeholder, text: $text, prompt: Text(placeholder).foregroundStyle(Colors.lightGreyGreen), axis: .vertical)
      .lineLimit(lines)
      .style(Styles.body1.size(16))
      .tint(Colors.orange)
      .padding(16)
      .sketchCard(seed: UInt64(limit))
      .onChange(of: text) { if text.count > limit { text = String(text.prefix(limit)) } }
  }
}


// MARK: - Preview
#Preview { PreviewBox { SketchTextArea(placeholder: .visitMessageExample, text: .constant(""), limit: 200, lines: 3...6) } }

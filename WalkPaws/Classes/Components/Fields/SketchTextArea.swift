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
            .font(Fonts.Manrope.medium(16))
            .foregroundStyle(Colors.darkGreen)
            .tint(Colors.orange)
            .padding(16)
            .sketchCard(seed: UInt64(limit))
            .onChange(of: text) { if text.count > limit { text = String(text.prefix(limit)) } }
    }
}

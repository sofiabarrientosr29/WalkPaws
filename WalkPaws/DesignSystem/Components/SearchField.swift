import SwiftUI

struct SearchField: View
{
    let placeholder: String
    @Binding var text: String
    
    var body: some View
    {
        HStack(spacing: 10)
        {
            TextField(placeholder, text: $text, prompt: Text(placeholder).foregroundStyle(Colors.lightGreyGreen))
                .font(Fonts.Manrope.bold(15))
                .foregroundStyle(Colors.darkGreen)
                .tint(Colors.orange)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .frame(maxHeight: .infinity)
            
            if text.isEmpty
            {
                Image("icn_search")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .accessibilityHidden(true)
            }
            else
            {
                Button { text = "" } label:
                {
                    Image(systemName: "xmark")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Colors.darkGreen)
                        .frame(width: 30, height: 30)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Borrar búsqueda")
            }
        }
        .padding(.horizontal, 18)
        .frame(height: 54)
        .sketchCard(radius: 24, seed: 9)
    }
}

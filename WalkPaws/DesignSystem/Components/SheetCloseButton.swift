import SwiftUI

struct SheetCloseButton: View
{
    @Environment(\.dismiss) private var dismiss
    
    var body: some View
    {
        Button { dismiss() } label:
        {
            Image(systemName: "xmark")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Colors.darkGreen)
                .frame(width: 40, height: 40)
                .background(Colors.beis, in: .circle)
                .overlay { SketchShape(radius: 20, seed: 7).stroke(Colors.darkGreen, lineWidth: 1.8) }
        }
        .buttonStyle(.plain)
        .padding(30)
        .accessibilityLabel("Cerrar")
    }
}

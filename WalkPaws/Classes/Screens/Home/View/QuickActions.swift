import SwiftUI

/// Bloque verde con los accesos directos al buscador.
struct QuickActions: View
{
    let onSearch: (SearchType, ShelterFilter?) -> Void
    
    var body: some View
    {
        HStack(spacing: 0)
        {
            action(.shelters, icon: .icoHome) { onSearch(.shelters, nil) }
            separator
            action(.nearMe, icon: .icoPin) { onSearch(.shelters, .nearby) }
            separator
            action(.friends, icon: .icoPeople) { onSearch(.users, nil) }
        }
        .padding(.vertical, 16)
        .background(Colors.darkGreen, in: SketchShape(radius: 20, seed: 12, wobble: 1.6))
    }
    
    private var separator: some View
    {
        DashedLine()
            .stroke(Colors.beis.opacity(0.6), style: StrokeStyle(lineWidth: 1.5, dash: [5, 5]))
            .frame(width: 1, height: 74)
    }
    
    private func action(_ title: LocalizedStringResource, icon: ImageResource, perform: @escaping () -> Void) -> some View
    {
        Button(action: perform)
        {
            VStack(spacing: 6)
            {
                Image(icon).resizable().scaledToFit().frame(width: 52, height: 52)
                Text(title).font(Fonts.hand(15)).foregroundStyle(Colors.beis)
            }
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

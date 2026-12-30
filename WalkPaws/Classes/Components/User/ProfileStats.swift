import SwiftUI

/// Un número del perfil, con su icono. Con acción, se puede tocar.
struct ProfileStat
{
    let icon: ImageResource
    /// `nil` mientras no se sabe.
    let value: Int?
    let title: LocalizedStringResource
    var action: (() -> Void)?
}

/// Los números de un perfil, en fila.
struct ProfileStats: View
{
    let items: [ProfileStat]
    
    var body: some View
    {
        HStack(spacing: 4)
        {
            ForEach(items.indices, id: \.self)
            {
                index in
                Button { items[index].action?() } label: { stat(items[index]) }
                    .buttonStyle(.plain)
                    .allowsHitTesting(items[index].action != nil)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 14)
        .background(Colors.superLightGreen, in: SketchShape(radius: 20, seed: 12, wobble: 1.6))
    }
    
    private func stat(_ item: ProfileStat) -> some View
    {
        HStack(spacing: 6)
        {
            Image(item.icon)
                .iconSize(20)
                .foregroundStyle(Colors.darkGreen)
                .frame(width: 36, height: 36)
                .background(Colors.leaf, in: SketchShape(radius: 18, seed: 7))
            
            VStack(alignment: .leading, spacing: 0)
            {
                Text(item.value.map { $0.formatted(.number.locale(LanguageManager.shared.locale)) } ?? "–").style(Styles.card)
                Text(item.title).style(Styles.text5)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}

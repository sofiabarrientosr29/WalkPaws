import SwiftUI

/// Perro del refugio con lo que necesita: salir, descansar o nada.
struct ManagedDogRow: View
{
    let dog: Dog
    
    var body: some View
    {
        HStack(spacing: 12)
        {
            DogPhoto(dog: dog, drawingPadding: 6)
                .frame(width: 74, height: 74)
                .clipShape(SketchShape(radius: 16, seed: 8))
            
            VStack(alignment: .leading, spacing: 3)
            {
                Text(dog.name).font(Fonts.hand(19)).foregroundStyle(Colors.darkGreen)
                Text(dog.lastWalkText).font(Fonts.Manrope.medium(13)).foregroundStyle(Colors.gray)
                
                HStack(spacing: 6)
                {
                    tag(dog.needText, fill: dog.needsWalk ? Colors.yellow : Colors.leaf)
                    
                    if let cost = dog.operation_cost
                    {
                        tag((Double(min(dog.operation_raised, cost)) / Double(cost)).formatted(.percent.precision(.fractionLength(0)).rounded(rule: .down).locale(AppLanguage.shared.locale)), icon: "cross.case.fill", fill: Colors.softOrange)
                    }
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.system(size: 14, weight: .bold)).foregroundStyle(Colors.green)
        }
        .padding(12)
        .sketchCard(seed: UInt64(dog.name.count + 30))
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
    
    private func tag(_ text: String, icon: String? = nil, fill: Color) -> some View
    {
        HStack(spacing: 4)
        {
            if let icon { Image(systemName: icon).font(.system(size: 10, weight: .bold)) }
            Text(text).font(Fonts.Manrope.bold(12))
        }
        .foregroundStyle(Colors.darkGreen)
        .padding(.horizontal, 9)
        .padding(.vertical, 3)
        .background(fill, in: .capsule)
    }
}

// MARK: - Necesidad de paseo
extension Dog
{
    /// Días que puede esperar entre paseos: cuanta más energía, menos.
    private var daysBetweenWalks: Double
    {
        switch energy
        {
        case .high: 1
        case .medium: 2
        case .low: 3
        }
    }
    
    var needsWalk: Bool
    {
        guard canWalk else { return false }
        guard let last_walk_at else { return true }
        return Date.now.timeIntervalSince(last_walk_at) > daysBetweenWalks * 86400
    }
    
    var needText: String
    {
        if !canWalk { return statusText }
        return needsWalk ? tr("Necesita salir") : tr("Ya ha paseado")
    }
    
    var lastWalkText: String
    {
        guard let last_walk_at else { return tr("Aún no ha paseado") }
        return tr("Último paseo: \(last_walk_at.formatted(.relative(presentation: .named).locale(AppLanguage.shared.locale)))")
    }
}

import SwiftUI

struct AchievementCard: View
{
    let achievement: Achievement
    
    var body: some View
    {
        VStack(spacing: 8)
        {
            Image(systemName: achievement.icon)
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(achievement.isDone ? Colors.darkGreen : Colors.lightGreyGreen)
                .frame(width: 58, height: 58)
                .background(achievement.isDone ? Colors.yellow : Colors.superLightGreen, in: SketchShape(radius: 29, seed: 7))
                .overlay { SketchShape(radius: 29, seed: 7).stroke(achievement.isDone ? Colors.darkGreen : Colors.lightGreenFooter, lineWidth: 1.8) }
            
            Text(achievement.title).font(Fonts.hand(16)).foregroundStyle(Colors.darkGreen).lineLimit(1).minimumScaleFactor(0.7)
            
            Text(achievement.detail)
                .font(Fonts.Manrope.medium(12))
                .foregroundStyle(Colors.gray)
                .multilineTextAlignment(.center)
                .lineLimit(2, reservesSpace: true)
            
            SketchProgress(value: Double(achievement.value) / Double(achievement.goal), color: achievement.isDone ? Colors.lightGreenFooter : Colors.orange, height: 12)
            
            Text(achievement.isDone ? tr("¡Conseguido!") : "\(achievement.value)/\(achievement.goal)")
                .font(Fonts.Manrope.bold(12))
                .foregroundStyle(Colors.green)
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .sketchCard(fill: achievement.isDone ? Colors.softYellow : .white, seed: UInt64(achievement.goal + 11))
        .accessibilityElement(children: .combine)
    }
}

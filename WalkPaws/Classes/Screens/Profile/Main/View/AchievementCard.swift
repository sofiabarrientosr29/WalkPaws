import SwiftUI

struct AchievementCard: View
{
  let achievement: Achievement
  
  var body: some View
  {
    VStack(spacing: 8)
    {
      Image(achievement.icon)
        .iconSize(31)
        .foregroundStyle(achievement.isDone ? Colors.darkGreen : Colors.lightGreyGreen)
        .frame(width: 58, height: 58)
        .background(achievement.isDone ? Colors.yellow : Colors.superLightGreen, in: SketchShape(radius: 29, seed: 7))
        .overlay { SketchShape(radius: 29, seed: 7).stroke(achievement.isDone ? Colors.darkGreen : Colors.lightGreenFooter, lineWidth: 1.8) }
      
      Text(achievement.title).style(Styles.cellTitleSmall.size(16)).lineLimit(1).minimumScaleFactor(0.7)
      
      Text(achievement.detail)
        .style(Styles.detail3.size(12))
        .multilineTextAlignment(.center)
        .lineLimit(2, reservesSpace: true)
      
      SketchProgress(value: Double(achievement.value) / Double(achievement.goal), color: achievement.isDone ? Colors.lightGreenFooter : Colors.orange, height: 12)
      
      Text(achievement.isDone ? .achieved : "\(achievement.value)/\(achievement.goal)")
        .style(Styles.fieldLabel.size(12))
    }
    .frame(maxWidth: .infinity)
    .padding(12)
    .sketchCard(fill: achievement.isDone ? Colors.softYellow : .white, seed: UInt64(achievement.goal + 11))
    .accessibilityElement(children: .combine)
  }
}


// MARK: - Preview
#Preview
{
  PreviewBox
  {
    ForEach(Achievement.all(walks: PreviewData.walks, donated: 15).prefix(2)) { AchievementCard(achievement: $0) }
  }
}

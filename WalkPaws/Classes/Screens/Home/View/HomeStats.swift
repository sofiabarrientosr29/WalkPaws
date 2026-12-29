import SwiftUI

struct HomeStats: View
{
    @ObservedObject var state: HomeState
    
    var body: some View
    {
        HStack(spacing: 0)
        {
            stat(state.points, .yourPoints)
            
            DashedLine()
                .stroke(Colors.lightGreenFooter, style: StrokeStyle(lineWidth: 1.5, dash: [5, 5]))
                .frame(width: 1, height: 60)
            
            stat(state.walks.count, .completedWalks)
            
            DoodleArt(.dogSit).frame(height: 100)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 10)
        .sketchCard(fill: Colors.superLightGreen, seed: 33)
    }
    
    private func stat(_ value: Int, _ title: LocalizedStringResource) -> some View
    {
        VStack(spacing: 0)
        {
            Text(value, format: .number)
                .style(Styles.title1)
                .contentTransition(.numericText())
            
            Text(title)
                .style(Styles.text4)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

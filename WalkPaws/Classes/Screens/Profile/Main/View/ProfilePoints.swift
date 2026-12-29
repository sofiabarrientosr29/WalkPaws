import SwiftUI

struct ProfilePoints: View
{
    @ObservedObject var state: ProfileState
    
    var body: some View
    {
        HStack(spacing: 12)
        {
            VStack(alignment: .leading, spacing: 0)
            {
                Text(state.availablePoints, format: .number)
                    .font(Fonts.hand(40))
                    .foregroundStyle(Colors.darkGreen)
                
                Text(.pointsAvailable)
                    .style(Styles.text3)
            }
            .accessibilityElement(children: .combine)
            
            Spacer(minLength: 0)
            
            VStack(alignment: .trailing, spacing: 6)
            {
                pointsLine(.earned, state.earnedPoints)
                pointsLine(.donated, state.donatedPoints)
            }
        }
        .padding(16)
        .sketchCard(fill: Colors.softOrange, seed: 43)
    }
    
    private func pointsLine(_ title: LocalizedStringResource, _ value: Int) -> some View
    {
        HStack(spacing: 8)
        {
            Text(title).style(Styles.text3)
            Text(value, format: .number).style(Styles.value)
        }
        .accessibilityElement(children: .combine)
    }
}

import SwiftUI

struct DogPoints: View
{
    @ObservedObject var state: DogDetailState
    let onDonate: () -> Void
    
    var body: some View
    {
        if let title = state.dog.operationTitle, let cost = state.dog.operationCost
        {
            OperationCard(title: title, raised: state.dog.operationRaised, cost: cost, payout: state.payout, onDonate: state.session.isShelter ? nil : onDonate)
        }
        else
        {
            HStack(spacing: 12)
            {
                VStack(alignment: .leading, spacing: 0)
                {
                    Text(state.dog.pointsReceived, format: .number)
                        .style(Styles.title2)
                        .contentTransition(.numericText())
                    
                    Text(state.dog.pointsReceived == 1 ? .pointReceived : .pointsReceived)
                        .style(Styles.text4)
                }
                .accessibilityElement(children: .combine)
                
                Spacer(minLength: 0)
                if !state.session.isShelter { DonateButton(action: onDonate) }
            }
            .padding(16)
            .sketchCard(fill: Colors.softOrange, seed: 31)
        }
    }
}

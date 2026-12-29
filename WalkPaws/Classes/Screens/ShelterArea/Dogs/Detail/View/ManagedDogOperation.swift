import SwiftUI

struct ManagedDogOperation: View
{
    @ObservedObject var state: ManagedDogState
    let dog: Dog
    let onDonations: () -> Void
    
    var body: some View
    {
        DetailSection(title: .donations)
        {
            if let title = dog.operationTitle, let cost = dog.operationCost
            {
                OperationCard(title: title, raised: dog.operationRaised, cost: cost, payout: state.store.payouts.first { $0.dogId == dog.id && dog.operationCollectedAt != nil }, isForShelter: true)
                
                if dog.operationLeft == 0, dog.operationCollectedAt == nil || state.store.pendingInvoices.contains(where: { $0.dogId == dog.id })
                {
                    PrimaryButton(title: .goToPayouts) { onDonations() }
                }
            }
            
            Text(dog.pointsReceived == 1 ? .totalPointReceived : .totalPointsReceived(dog.pointsReceived))
                .style(Styles.text2)
        }
    }
}

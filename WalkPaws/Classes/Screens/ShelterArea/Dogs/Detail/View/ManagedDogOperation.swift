import SwiftUI

/// Solo sale en los perros que necesitan donaciones.
struct ManagedDogOperation: View
{
  @ObservedObject var state: ManagedDogState
  let dog: Dog
  let onDonations: () -> Void
  let onDonors: () -> Void
  
  var body: some View
  {
    if let title = dog.operationTitle, let cost = dog.operationCost
    {
      DetailSection(title: .donations)
      {
        OperationCard(title: title, raised: dog.operationRaised, cost: cost, payout: state.store.payout(of: dog), isForShelter: true, onDonors: onDonors)
        
        if dog.operationLeft == 0, dog.operationCollectedAt == nil || state.store.pendingInvoices.contains(where: { $0.dogId == dog.id })
        {
          PrimaryButton(title: .goToPayouts) { onDonations() }
        }
      }
    }
  }
}


// MARK: - Preview
#Preview { PreviewBox { ManagedDogOperation(state: PreviewData.managedDog, dog: PreviewData.operationDog, onDonations: {}, onDonors: {}) } }

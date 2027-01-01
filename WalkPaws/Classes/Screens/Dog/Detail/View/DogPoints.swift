import SwiftUI

/// La recaudación de su operación. Los perros que no necesitan donaciones no enseñan nada.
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
  }
}


// MARK: - Preview
#Preview { PreviewBox { DogPoints(state: PreviewData.operationDetail) {} } }

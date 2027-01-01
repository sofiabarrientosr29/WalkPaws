import SwiftUI

struct ManagedDogWalks: View
{
  @ObservedObject var state: ManagedDogState
  let onWalk: (ShelterWalk) -> Void
  
  var body: some View
  {
    let walks = state.store.walks(of: state.dogId)
    let meters = walks.reduce(0) { $0 + $1.distance }
    
    return DetailSection(title: .itsWalks)
    {
      if walks.isEmpty { Text(.notWalkedWithApp).style(Styles.detail1) }
      else
      {
        Text(.walksAndDistance(walks.count, (Double(meters) / 1000).formatted(.number.precision(.fractionLength(1)).locale(LanguageManager.shared.locale))))
          .style(Styles.text2)
      }
      
      ForEach(walks.prefix(20)) { ShelterWalkRow(walk: $0, showsDog: false, onWalk: onWalk) }
    }
  }
}


// MARK: - Preview
#Preview { PreviewBox { ManagedDogWalks(state: PreviewData.managedDog) { _ in } } }

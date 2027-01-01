import SwiftUI

struct HomeOperations: View
{
  @ObservedObject var state: HomeState
  let onDog: (Dog) -> Void
  
  var body: some View
  {
    VStack(alignment: .leading, spacing: 10)
    {
      Text(.theyNeedYourHelp)
        .style(Styles.section.size(23))
        .accessibilityAddTraits(.isHeader)
        .padding(.horizontal, 20)
      
      DogRow(dogs: state.operationDogs, onDog: onDog)
    }
  }
}


// MARK: - Preview
#Preview { PreviewBox { HomeOperations(state: PreviewData.home) { _ in } } }

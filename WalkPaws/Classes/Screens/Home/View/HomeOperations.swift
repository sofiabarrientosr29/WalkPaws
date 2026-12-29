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
                .font(Fonts.hand(23))
                .foregroundStyle(Colors.darkGreen)
                .accessibilityAddTraits(.isHeader)
                .padding(.horizontal, 20)
            
            DogRow(dogs: state.operationDogs, onDog: onDog)
        }
    }
}

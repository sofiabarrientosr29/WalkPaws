import SwiftUI

/// Primer paso: a qué refugio voy.
struct WalkStartScreen: View
{
    @StateObject var viewModel = WalkStartViewModel()
    @Binding var isScrolled: Bool
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            WalkStartView(
                isScrolled: $isScrolled,
                onShelter: viewModel.openShelter
            )
        }
    }
}


struct WalkStartView: View
{
    @Binding var isScrolled: Bool
    var onShelter: (Shelter) -> Void = { _ in }
    
    
    // MARK: - Body
    var body: some View
    {
        ShelterFinderScreen(isScrolled: $isScrolled, onSelect: onShelter)
        {
            VStack(alignment: .leading, spacing: 2)
            {
                Text(.whoDoWeWalk)
                    .font(Fonts.hand(27))
                    .foregroundStyle(Colors.darkGreen)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .accessibilityAddTraits(.isHeader)
                
                Text(.goToShelter)
                    .style(Styles.text2)
            }
        }
    }
}


// MARK: - Preview
#Preview { WalkStartView(isScrolled: .constant(false)) }

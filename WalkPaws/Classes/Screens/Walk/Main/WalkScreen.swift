import SwiftUI

/// Sección Pasear: elegir refugio, paseo en curso o resumen al terminar.
struct WalkScreen: View
{
    @StateObject var viewModel = WalkViewModel()
    @Binding var isScrolled: Bool
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            WalkView(
                isScrolled: $isScrolled,
                onClose: viewModel.closeSummary
            )
        }
    }
}


struct WalkView: View
{
    @Binding var isScrolled: Bool
    var onClose: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        Group
        {
            if let summary = WalkManager.shared.summary { WalkSummaryScreen(summary: summary, onClose: onClose) }
            else if let walk = WalkManager.shared.active { ActiveWalkScreen(walk: walk) }
            else { WalkStartScreen(isScrolled: $isScrolled) }
        }
    }
}


// MARK: - Preview
#Preview { WalkView(isScrolled: .constant(false)) }

import SwiftUI

struct SearchEmpty: View
{
    @ObservedObject var state: SearchState
    let onSearch: () async -> Void
    
    var body: some View
    {
        if state.isLoading
        {
            ProgressView().tint(Colors.darkGreen).padding(.top, 40)
        }
        else if state.hasError
        {
            VStack(spacing: 14)
            {
                DoodleMessage(image: .dogSearch, title: .weLostTheTrail, message: .dataNotLoaded)
                textButton(.tryAgain) { Task { await onSearch() } }
            }
        }
        else
        {
            VStack(spacing: 14)
            {
                DoodleMessage(image: .dogSearch, title: .noScentHere, message: .tryAnotherSearch)
                
                if state.hasFilters
                {
                    textButton(.clearFilters) { state.clearFilters() }
                }
            }
        }
    }
    
    private func textButton(_ title: LocalizedStringResource, action: @escaping () -> Void) -> some View
    {
        Button(title, action: action)
            .style(Styles.button)
            .underline()
    }
}

import SwiftUI

/// Elegir a qué refugio se propone la visita.
struct ShelterPickerScreen: View
{
    @StateObject var viewModel: ShelterPickerViewModel
    
    
    // MARK: - Init
    init(onSelect: @escaping (Shelter) -> Void)
    {
        _viewModel = StateObject(wrappedValue: ShelterPickerViewModel(onSelect: onSelect))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            ShelterPickerView(onSelect: viewModel.select)
        }
    }
}


struct ShelterPickerView: View
{
    var onSelect: (Shelter) -> Void = { _ in }
    
    
    // MARK: - Body
    var body: some View
    {
        ShelterFinderScreen(isScrolled: .constant(false), onSelect: onSelect)
        {
            Text(.chooseAShelter).style(Styles.title3).accessibilityAddTraits(.isHeader)
        }
        .detailScreen()
    }
}


// MARK: - Preview
#Preview { ShelterPickerView() }

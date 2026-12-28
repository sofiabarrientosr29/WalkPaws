import SwiftUI

/// Elegir a qué refugio se propone la visita.
struct ShelterPickerView: View
{
    let onSelect: (Shelter) -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View
    {
        ShelterFinder(isScrolled: .constant(false), onSelect: { onSelect($0); dismiss() })
        {
            Text("Elige un refugio").font(Fonts.hand(28)).foregroundStyle(Colors.darkGreen).accessibilityAddTraits(.isHeader)
        }
        .detailScreen()
    }
}

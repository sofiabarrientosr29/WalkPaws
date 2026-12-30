import SwiftUI

struct LanguageRow: View
{
    var body: some View
    {
        HStack
        {
            Text(.language).style(Styles.value)
            Spacer()
            
            Menu
            {
                Picker(.language, selection: Bindable(LanguageManager.shared).current)
                {
                    ForEach(LanguageManager.Option.allCases, id: \.self) { Text($0.name).tag($0) }
                }
            }
            label: { SketchChip(title: .text(LanguageManager.shared.current.name), icon: .icnGlobe, isOn: false) }
            .accessibilityLabel(.language)
            .accessibilityValue(LanguageManager.shared.current.name)
        }
    }
}

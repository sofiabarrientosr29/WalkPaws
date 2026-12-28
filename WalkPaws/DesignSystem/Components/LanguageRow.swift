import SwiftUI

struct LanguageRow: View
{
    var body: some View
    {
        HStack
        {
            Text("Idioma").font(Fonts.Manrope.bold(16)).foregroundStyle(Colors.darkGreen)
            Spacer()
            
            Menu
            {
                Picker("Idioma", selection: Bindable(AppLanguage.shared).current)
                {
                    ForEach(AppLanguage.Option.allCases, id: \.self) { Text($0.name).tag($0) }
                }
            }
            label: { SketchChip(title: AppLanguage.shared.current.name, icon: "globe", isOn: false) }
            .accessibilityLabel("Idioma")
            .accessibilityValue(AppLanguage.shared.current.name)
        }
    }
}

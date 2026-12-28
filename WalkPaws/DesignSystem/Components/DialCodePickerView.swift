import SwiftUI

/// Elegir el prefijo buscando por país o por número.
struct DialCodePickerView: View
{
    @Binding var selection: DialCode
    
    @State private var text = ""
    @Environment(\.dismiss) private var dismiss
    
    private var locale: Locale { AppLanguage.shared.locale }
    
    private var others: [DialCode]
    {
        DialCode.all
            .filter { !DialCode.frequent.contains($0) }
            .sorted { $0.name(in: locale).localizedStandardCompare($1.name(in: locale)) == .orderedAscending }
    }
    
    private var results: [DialCode]
    {
        let text = text.trimmed
        guard !text.isEmpty else { return DialCode.frequent + others }
        
        let digits = text.filter(\.isNumber)
        return (DialCode.frequent + others).filter
        {
            $0.name(in: locale).localizedStandardContains(text) || (!digits.isEmpty && $0.code.hasPrefix(digits))
        }
    }
    
    var body: some View
    {
        let results = results
        
        ScrollView
        {
            LazyVStack(alignment: .leading, spacing: 0)
            {
                Text("Prefijo del país").font(Fonts.hand(28)).foregroundStyle(Colors.darkGreen).accessibilityAddTraits(.isHeader)
                SearchField(placeholder: tr("Busca un país o un prefijo"), text: $text).padding(.vertical, 14)
                
                if results.isEmpty
                {
                    DoodleMessage(image: .dogSearch, title: tr("Aquí no huele a nada"), message: tr("Prueba con otra búsqueda."))
                        .frame(maxWidth: .infinity)
                        .padding(.top, 12)
                }
                
                ForEach(results)
                {
                    country in
                    Button { selection = country; dismiss() } label: { row(country) }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(country == selection ? .isSelected : [])
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .multilineTextAlignment(.leading)
        .scrollDismissesKeyboard(.immediately)
        .detailScreen()
    }
    
    private func row(_ country: DialCode) -> some View
    {
        HStack(spacing: 12)
        {
            Text(verbatim: country.flag).font(.system(size: 26)).accessibilityHidden(true)
            Text(verbatim: country.name(in: locale)).font(Fonts.Manrope.bold(16)).foregroundStyle(Colors.darkGreen).multilineTextAlignment(.leading)
            Spacer(minLength: 0)
            Text(verbatim: "+\(country.code)").font(Fonts.Manrope.medium(15)).foregroundStyle(Colors.green)
            if country == selection { Image(systemName: "checkmark").font(.system(size: 14, weight: .bold)).foregroundStyle(Colors.orange) }
        }
        .padding(.vertical, 12)
        .contentShape(.rect)
        .overlay(alignment: .bottom) { Colors.superLightGreen.frame(height: 1) }
    }
}

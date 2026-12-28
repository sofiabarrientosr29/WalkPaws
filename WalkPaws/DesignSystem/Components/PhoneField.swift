import SwiftUI

/// Teléfono con el prefijo del país aparte. `phone` queda como "+34600111222", o vacío si no hay número.
struct PhoneField: View
{
    @Binding var phone: String
    
    @State private var country: DialCode
    @State private var number: String
    @State private var isChoosing = false
    
    init(phone: Binding<String>)
    {
        _phone = phone
        
        let saved = DialCode.split(phone.wrappedValue)
        _country = State(initialValue: saved?.country ?? .spain)
        _number = State(initialValue: saved?.number ?? phone.wrappedValue.filter(\.isNumber))
    }
    
    var body: some View
    {
        HStack(spacing: 10)
        {
            Button { isChoosing = true } label:
            {
                HStack(spacing: 6)
                {
                    Text(verbatim: "\(country.flag) +\(country.code)").font(Fonts.Manrope.bold(15)).lineLimit(1)
                    Image(systemName: "chevron.down").font(.system(size: 11, weight: .bold))
                }
                .foregroundStyle(Colors.darkGreen)
                .fixedSize()
                .padding(.horizontal, 12)
                .frame(height: 54)
                .sketchCard(lineWidth: 1.6, radius: 16, seed: 11, offset: 2)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Prefijo del país")
            .accessibilityValue(Text(verbatim: "\(country.name(in: AppLanguage.shared.locale)), +\(country.code)"))
            
            AppTextField(placeholder: tr("Número de teléfono"), icon: "icn_phone", kind: .phone, text: $number)
        }
        .onChange(of: number)
        {
            // Al pegar o autorrellenar el número puede venir con su prefijo.
            if let parts = DialCode.split(number, preferring: country) { (country, number) = parts }
            update()
        }
        .onChange(of: country) { update() }
        .fullScreenCover(isPresented: $isChoosing) { DialCodePickerView(selection: $country) }
    }
    
    private func update()
    {
        let digits = number.filter(\.isNumber)
        phone = digits.isEmpty ? "" : "+\(country.code)\(digits)"
    }
}

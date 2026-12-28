import SwiftUI

/// Casillas para un código numérico. Un único campo invisible recibe el texto,
/// así funcionan el borrado, el pegado y el autorrelleno.
struct CodeField: View
{
    static let length = 5
    
    @Binding var code: String
    @FocusState private var isFocused: Bool
    
    var body: some View
    {
        HStack(spacing: 7)
        {
            ForEach(0..<Self.length, id: \.self) { box(at: $0) }
        }
        .accessibilityHidden(true)
        .overlay
        {
            TextField("", text: $code)
                .accessibilityLabel("Código")
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                .focused($isFocused)
                .foregroundStyle(.clear)
                .tint(.clear)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(.rect)
                .onTapGesture { isFocused = true }
        }
        .onChange(of: code)
        {
            _, value in
            let clean = String(value.filter { $0.isASCII && $0.isNumber }.prefix(Self.length))
            
            if clean != value { code = clean }
            if clean.count == Self.length { isFocused = false }
        }
    }
    
    private func box(at index: Int) -> some View
    {
        let digits = Array(code)
        let isCurrent = isFocused && index == digits.count
        
        return Colors.grayGreen
            .aspectRatio(51 / 47, contentMode: .fit)
            .overlay
            {
                Text(index < digits.count ? String(digits[index]) : "")
                    .font(Fonts.Manrope.bold(22))
                    .foregroundStyle(Colors.darkGreen)
            }
            .clipShape(.rect(cornerRadius: 14))
            .overlay
            {
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(isCurrent ? Colors.darkGreen : Colors.lightGreen, lineWidth: isCurrent ? 2 : 1)
            }
    }
}

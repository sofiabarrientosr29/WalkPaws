import SwiftUI

struct AppTextField: View
{
    enum Kind
    {
        case normal
        case email
        case phone
        case password
    }
    
    let placeholder: LocalizedStringResource
    let icon: ImageResource
    var kind: Kind = .normal
    @Binding var text: String
    
    @State private var isPasswordVisible = false
    
    var body: some View
    {
        HStack(spacing: 7)
        {
            Image(icon)
                .resizable()
                .scaledToFit()
                .frame(width: 30, height: 30)
                .accessibilityHidden(true)
            
            input
                .style(Styles.button)
                .tint(Colors.darkGreen)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            if kind == .password
            {
                eyeButton
            }
        }
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity)
        .frame(height: 54)
        .sketchCard(lineWidth: 1.6, radius: 16, seed: UInt64(placeholder.key.count + 3), offset: 2)
    }
    
    private var prompt: Text
    {
        Text(placeholder)
            .font(Fonts.Manrope.regular(15))
            .foregroundStyle(Colors.lightGreyGreen)
    }
    
    @ViewBuilder
    private var input: some View
    {
        switch kind
        {
        case .normal:
            TextField(placeholder, text: $text, prompt: prompt)
                .textInputAutocapitalization(.words)
            
        case .email:
            TextField(placeholder, text: $text, prompt: prompt)
                .keyboardType(.emailAddress)
                .textContentType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            
        case .phone:
            TextField(placeholder, text: $text, prompt: prompt)
                .keyboardType(.phonePad)
                .textContentType(.telephoneNumber)
            
        case .password:
            Group
            {
                if isPasswordVisible
                {
                    TextField(placeholder, text: $text, prompt: prompt)
                }
                else
                {
                    SecureField(placeholder, text: $text, prompt: prompt)
                }
            }
            .textContentType(.password)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
        }
    }
    
    private var eyeButton: some View
    {
        Button
        {
            isPasswordVisible.toggle()
        }
        label:
        {
            Image(isPasswordVisible ? .icnEyeOpen : .icnEyeClose)
                .resizable()
                .scaledToFit()
                .frame(width: 30, height: 30)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isPasswordVisible ? .hidePassword : .showPassword)
    }
}

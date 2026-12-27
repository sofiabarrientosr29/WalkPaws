import SwiftUI

struct RegisterView: View
{
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var email = ""
    @State private var phone = "+"
    @State private var password = ""
    @State private var passwordConfirmation = ""
    @State private var isTermsAccepted = false
    @State private var isLoading = false
    @State private var alert: AppAlert?
    
    var body: some View
    {
        AuthScaffold(title: "Crear Cuenta", description: Text("Únete a WalkPaws y empieza a hacer la diferencia"))
        {
            VStack(alignment: .leading, spacing: 12)
            {
                HStack(spacing: 12)
                {
                    AppTextField(placeholder: "Nombre", icon: "icn_user", text: $firstName)
                    AppTextField(placeholder: "Apellidos", icon: "icn_user", text: $lastName)
                }
                
                AppTextField(placeholder: "Correo electrónico", icon: "icn_email", kind: .email, text: $email)
                AppTextField(placeholder: "Número de teléfono", icon: "icn_phone", kind: .phone, text: $phone)
                AppTextField(placeholder: "Contraseña", icon: "icn_lock", kind: .password, text: $password)
                AppTextField(placeholder: "Confirmar Contraseña", icon: "icn_lock", kind: .password, text: $passwordConfirmation)
                
                termsButton
                
                PrimaryButton(title: "Registrarse", isLoading: isLoading, action: register)
                    .padding(.top, 22)
            }
        }
        .appAlert($alert)
    }
    
    private var termsButton: some View
    {
        Button { isTermsAccepted.toggle() } label:
        {
            HStack(spacing: 6)
            {
                Image(isTermsAccepted ? "icn_square_fill" : "icn_square_empty")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                
                Text("Acepto la \(Text("Política de Privacidad").font(Fonts.Manrope.bold(13)).underline())")
                    .font(Fonts.Manrope.regular(13))
                    .foregroundStyle(Colors.green)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isTermsAccepted ? .isSelected : [])
    }
    
    private func register()
    {
        let fields = [firstName, lastName, email, phone, password, passwordConfirmation].map(\.trimmed)
        
        guard !fields.contains(""), phone.trimmed != "+" else
        {
            alert = AppAlert(title: "Campos incompletos", message: "Por favor, rellena todos los campos.")
            return
        }
        
        guard isTermsAccepted else
        {
            alert = AppAlert(title: "Política de privacidad", message: "Debes aceptar la política de privacidad.")
            return
        }
        
        guard EmailValidator.isValid(email.trimmed) else
        {
            alert = AppAlert(title: "Email no válido", message: "Por favor, introduce un correo electrónico válido.")
            return
        }
        
        guard password.trimmed == passwordConfirmation.trimmed else
        {
            alert = AppAlert(title: "Contraseñas distintas", message: "Las contraseñas no coinciden.")
            return
        }
        
        isLoading = true
        
        Task
        {
            defer { isLoading = false }
            
            do
            {
                try await AuthRequest.shared.register(
                    firstName: firstName.trimmed,
                    lastName: lastName.trimmed,
                    email: email.trimmed.lowercased(),
                    phone: phone.trimmed,
                    password: password.trimmed
                )
                
                alert = AppAlert(title: "Registro correcto", message: "Usuario creado correctamente.")
            }
            catch
            {
                alert = AppAlert(title: "Error al registrarse", message: error.localizedDescription)
            }
        }
    }
}

#Preview { RegisterView() }

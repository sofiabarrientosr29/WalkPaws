import SwiftUI

struct RegisterView: View
{
    /// El registro de refugio crea la cuenta de la persona de contacto; los datos del refugio se piden después.
    let isShelter: Bool
    let onConfirmEmail: () -> Void
    
    @Environment(AppSession.self) private var session
    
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
        AuthScaffold(
            title: isShelter ? tr("Cuenta de refugio") : tr("Crear Cuenta"),
            description: isShelter ? Text("Paso 1 de 2. ¿Quién va a llevar la cuenta?") : Text("Únete a WalkPaws y empieza a hacer la diferencia"),
            drawing: isShelter ? .hero : .dogWalk
        )
        {
            VStack(alignment: .leading, spacing: 14)
            {
                HStack(spacing: 12)
                {
                    AppTextField(placeholder: tr("Nombre"), icon: "icn_user", text: $firstName)
                    AppTextField(placeholder: tr("Apellidos"), icon: "icn_user", text: $lastName)
                }
                
                AppTextField(placeholder: tr("Correo electrónico"), icon: "icn_email", kind: .email, text: $email)
                AppTextField(placeholder: tr("Número de teléfono"), icon: "icn_phone", kind: .phone, text: $phone)
                AppTextField(placeholder: tr("Contraseña"), icon: "icn_lock", kind: .password, text: $password)
                AppTextField(placeholder: tr("Confirmar Contraseña"), icon: "icn_lock", kind: .password, text: $passwordConfirmation)
                
                termsButton
                
                PrimaryButton(title: isShelter ? tr("Continuar") : tr("Registrarse"), isLoading: isLoading, action: register)
                    .padding(.top, 10)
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
            alert = AppAlert(title: tr("Campos incompletos"), message: tr("Por favor, rellena todos los campos."))
            return
        }
        
        guard isTermsAccepted else
        {
            alert = AppAlert(title: tr("Política de privacidad"), message: tr("Debes aceptar la política de privacidad."))
            return
        }
        
        guard EmailValidator.isValid(email.trimmed) else
        {
            alert = AppAlert(title: tr("Email no válido"), message: tr("Por favor, introduce un correo electrónico válido."))
            return
        }
        
        guard password.trimmed == passwordConfirmation.trimmed else
        {
            alert = AppAlert(title: tr("Contraseñas distintas"), message: tr("Las contraseñas no coinciden."))
            return
        }
        
        isLoading = true
        
        Task
        {
            defer { isLoading = false }
            
            do
            {
                let hasSession = try await AuthRequest.shared.register(
                    firstName: firstName.trimmed,
                    lastName: lastName.trimmed,
                    email: email.trimmed.lowercased(),
                    phone: phone.trimmed,
                    password: password.trimmed,
                    asShelter: isShelter
                )
                
                if hasSession { await session.refresh() }
                else
                {
                    alert = .confirm(
                        tr("Registro correcto"),
                        message: isShelter ? tr("Confirma tu email y entra para enviar los datos del refugio.") : tr("Confirma tu email y ya puedes entrar."),
                        accept: tr("Entendido"),
                        action: onConfirmEmail
                    )
                }
            }
            catch
            {
                alert = AppAlert(title: tr("Error al registrarse"), message: error.localizedDescription)
            }
        }
    }
}

#Preview { RegisterView(isShelter: false, onConfirmEmail: {}).environment(AppSession()) }

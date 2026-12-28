import SwiftUI

/// Paso 2 del registro de refugio: enviar los datos y esperar la revisión.
struct ShelterApplicationView: View
{
    @Environment(AppSession.self) private var session
    
    @State private var application: ShelterApplication?
    @State private var hasLoaded = false
    @State private var hasError = false
    @State private var isWorking = false
    @State private var alert: AppAlert?
    
    var body: some View
    {
        ScrollView
        {
            VStack(spacing: 20)
            {
                if hasError
                {
                    DoodleMessage(image: .dogSearch, title: tr("No se pudo cargar"), message: tr("Revisa tu conexión e inténtalo de nuevo."))
                    PrimaryButton(title: tr("Reintentar")) { Task { await load() } }
                }
                else if !hasLoaded { ProgressView().tint(Colors.darkGreen).padding(.top, 120) }
                else if let application, application.status == .pending { pending(application) }
                else
                {
                    ShelterApplicationForm(previous: application) { await load() }
                }
                
                if hasLoaded || hasError { footer }
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 40)
        }
        .scrollDismissesKeyboard(.interactively)
        .statusBarShade()
        .refreshable { await check() }
        .background { AuthBackground() }
        .appAlert($alert)
        .task { await load() }
    }
    
    private func pending(_ application: ShelterApplication) -> some View
    {
        VStack(spacing: 14)
        {
            DoodleArt(.dogSearch).frame(height: 180)
            
            Text("Estamos revisando tu refugio").font(Fonts.hand(28)).foregroundStyle(Colors.darkGreen).accessibilityAddTraits(.isHeader)
            
            Text("Cuando lo aprobemos podrás añadir a tus perros y recibir donaciones. Vuelve a entrar para comprobarlo.")
                .font(Fonts.Manrope.medium(16))
                .foregroundStyle(Colors.green)
            
            VStack(alignment: .leading, spacing: 4)
            {
                Text(application.name).font(Fonts.hand(20)).foregroundStyle(Colors.darkGreen)
                Text(verbatim: "CIF \(application.cif)").font(Fonts.Manrope.medium(14)).foregroundStyle(Colors.green)
                Text("\(application.address), \(application.city)").font(Fonts.Manrope.medium(14)).foregroundStyle(Colors.green)
                Text("Enviada el \(application.created_at.formatted(.dateTime.day().month(.wide).year().locale(AppLanguage.shared.locale)))").font(Fonts.Manrope.regular(13)).foregroundStyle(Colors.gray)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .sketchCard(fill: Colors.softYellow, seed: 29)
            
            PrimaryButton(title: tr("Comprobar ahora"), isLoading: isWorking) { Task { await check() } }
        }
        .multilineTextAlignment(.center)
    }
    
    private var footer: some View
    {
        VStack(spacing: 16)
        {
            Button("No soy un refugio, quiero pasear perros")
            {
                alert = .confirm(tr("¿Pasar a cuenta de usuario?"), message: tr("Retiraremos la solicitud de refugio y podrás pasear perros con esta misma cuenta."), accept: tr("Quiero pasear perros"), action: becomeUser)
            }
            .font(Fonts.Manrope.bold(15))
            .foregroundStyle(Colors.darkGreen)
            .underline()
            .disabled(isWorking)
            
            LogoutButton()
        }
        .padding(.top, 6)
    }
    
    // MARK: - Actions
    private func load() async
    {
        do
        {
            application = try await ShelterAccountRequest.shared.getApplication()
            hasLoaded = true
            hasError = false
        }
        catch
        {
            guard !Task.isCancelled else { return }
            print("ERROR LOAD APPLICATION:", error)
            hasError = !hasLoaded
        }
    }
    
    /// Si ya está aprobada, la sesión pasa sola a la zona del refugio.
    private func check() async
    {
        isWorking = true
        defer { isWorking = false }
        
        await session.refresh()
        await load()
    }
    
    private func becomeUser()
    {
        isWorking = true
        
        Task
        {
            defer { isWorking = false }
            
            do
            {
                try await ShelterAccountRequest.shared.cancelApplication()
                try await AuthRequest.shared.becomeUser()
                await session.refresh()
            }
            catch
            {
                print("ERROR BECOME USER:", error)
                alert = AppAlert(title: tr("Error"), message: tr("Revisa tu conexión e inténtalo de nuevo."))
            }
        }
    }
}

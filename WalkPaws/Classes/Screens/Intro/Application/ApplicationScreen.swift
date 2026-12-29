import SwiftUI

/// Paso 2 del registro de refugio: enviar los datos y esperar la revisión.
struct ApplicationScreen: View
{
    @StateObject var viewModel = ApplicationViewModel()
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            ApplicationView(
                state: viewModel.state,
                onLoad: viewModel.load,
                onRefresh: viewModel.check,
                onCheck: { Task { await viewModel.check() } },
                onUser: viewModel.confirmUser,
                onLogout: viewModel.confirmLogout
            )
        }
        .task { await viewModel.load() }
    }
}


struct ApplicationView: View
{
    @ObservedObject var state: ApplicationState
    var onLoad: () async -> Void = {}
    var onRefresh: () async -> Void = {}
    var onCheck: () -> Void = {}
    var onUser: () -> Void = {}
    var onLogout: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            VStack(spacing: 20)
            {
                if state.hasError
                {
                    DoodleMessage(image: .dogSearch, title: .couldntLoad, message: .checkConnection)
                    PrimaryButton(title: .tryAgain) { Task { await onLoad() } }
                }
                else if !state.hasLoaded { ProgressView().tint(Colors.darkGreen).padding(.top, 120) }
                else if let application = state.application, application.status == .pending { pending(application) }
                else { ApplicationFormScreen(previous: state.application, onSent: onLoad) }
                
                if state.hasLoaded || state.hasError { footer }
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 40)
        }
        .scrollDismissesKeyboard(.interactively)
        .statusBarShade()
        .refreshable { await onRefresh() }
        .background { AuthBackground() }
    }
    
    private func pending(_ application: ShelterApplication) -> some View
    {
        VStack(spacing: 14)
        {
            DoodleArt(.dogSearch).frame(height: 180)
            
            Text(.wereReviewingYourShelter).style(Styles.title3).accessibilityAddTraits(.isHeader)
            
            Text(.approvedNextSteps)
                .style(Styles.text1)
            
            VStack(alignment: .leading, spacing: 4)
            {
                Text(application.name).style(Styles.card)
                Text(verbatim: "CIF \(application.cif)").style(Styles.text3)
                Text(verbatim: "\(application.address), \(application.city)").style(Styles.text3)
                Text(.sentOn(application.createdAt.formatted(.dateTime.day().month(.wide).year().locale(LanguageManager.shared.locale)))).style(Styles.note)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .sketchCard(fill: Colors.softYellow, seed: 29)
            
            PrimaryButton(title: .checkNow, isLoading: state.isWorking, action: onCheck)
        }
        .multilineTextAlignment(.center)
    }
    
    private var footer: some View
    {
        VStack(spacing: 16)
        {
            Button(.notAShelter, action: onUser)
            .style(Styles.button)
            .underline()
            .disabled(state.isWorking)
            
            LogoutButton(action: onLogout)
        }
        .padding(.top, 6)
    }
}


// MARK: - Preview
#Preview
{
    let params: Params = [
        "name": "Rescue Dogs",
        "cif": "G12345674",
        "address": "Calle Mayor 1",
        "city": "Madrid",
        "status": "pending"
    ]
    
    let state = ApplicationState()
    state.application = ShelterApplication.mapping(params)
    state.hasLoaded = true
    
    return ApplicationView(state: state)
}

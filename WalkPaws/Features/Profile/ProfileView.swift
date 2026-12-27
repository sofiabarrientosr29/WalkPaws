import SwiftUI

struct ProfileView: View
{
    private enum Tab { case walks, donations }
    
    private struct Selection: Identifiable
    {
        let dog: Dog
        let shelter: Shelter
        var id: UUID { dog.id }
    }
    
    let viewModel: ProfileViewModel
    @Binding var isScrolled: Bool
    let onWalk: () -> Void
    
    @Environment(AppSession.self) private var appSession
    @Environment(WalkSession.self) private var walkSession
    
    @State private var tab: Tab = .walks
    @State private var selected: Selection?
    @State private var isEditing = false
    @State private var isConfirmingLogout = false
    @State private var isLoggingOut = false
    @State private var alert: AppAlert?
    
    var body: some View
    {
        ScrollView
        {
            VStack(spacing: 20)
            {
                if let profile = viewModel.profile
                {
                    header(profile)
                    totals
                    points
                    history
                }
                else if viewModel.hasError
                {
                    DoodleMessage(image: "art_dog_search", title: "Hemos perdido el rastro", message: "No se pudo cargar tu perfil. Desliza hacia abajo para reintentar.")
                        .padding(.top, 40)
                }
                else
                {
                    ProgressView().tint(Colors.darkGreen).padding(.top, 120)
                }
                
                if viewModel.hasLoaded { logoutButton }
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 28)
        }
        .refreshable { await viewModel.load() }
        .onScrollGeometryChange(for: Bool.self, of: { $0.contentOffset.y > 0 }) { isScrolled = $1 }
        .task { await viewModel.load() }
        .appAlert($alert)
        .sheet(isPresented: $isEditing)
        {
            if let profile = viewModel.profile
            {
                EditProfileView(profile: profile, avatar: viewModel.avatar) { await viewModel.load() }
            }
        }
        .sheet(item: $selected, onDismiss: { Task { await viewModel.load() } }) { DogDetailView(dog: $0.dog, shelter: $0.shelter) }
    }
    
    // MARK: - Sections
    private func header(_ profile: Profile) -> some View
    {
        VStack(spacing: 0)
        {
            Color.clear
                .frame(height: 96)
                .overlay { Image("img_user_placeholder").resizable().scaledToFill() }
                .clipShape(SketchShape(radius: 18, seed: 5))
                .accessibilityHidden(true)
            
            ProfileAvatar(image: viewModel.avatar, name: profile.first_name)
                .padding(.top, -48)
            
            Text(profile.name)
                .font(Fonts.hand(25))
                .foregroundStyle(Colors.darkGreen)
                .multilineTextAlignment(.center)
                .padding(.top, 8)
                .accessibilityAddTraits(.isHeader)
            
            Text(profile.email)
                .font(Fonts.Manrope.medium(15))
                .foregroundStyle(Colors.green)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.top, 2)
            
            if let date = profile.created_at
            {
                Text("En WalkPaws desde \(date.formatted(.dateTime.month(.wide).year()))")
                    .font(Fonts.Manrope.regular(13))
                    .foregroundStyle(Colors.gray)
                    .padding(.top, 4)
            }
            
            Button { isEditing = true } label:
            {
                Label("Editar perfil", systemImage: "pencil")
                    .font(Fonts.Manrope.bold(15))
                    .foregroundStyle(Colors.darkGreen)
                    .padding(.horizontal, 18)
                    .frame(height: 42)
                    .sketchCard(fill: Colors.leaf, radius: 21, seed: 9)
                    .contentShape(.capsule)
            }
            .buttonStyle(.plain)
            .padding(.top, 12)
        }
        .padding(12)
        .padding(.bottom, 6)
        .sketchCard(seed: 41)
    }
    
    private var totals: some View
    {
        HStack(spacing: 0)
        {
            total(viewModel.walks.count.formatted(), viewModel.walks.count == 1 ? "Paseo" : "Paseos")
            separator
            total((Double(viewModel.meters) / 1000).formatted(.number.precision(.fractionLength(1))), "Kilómetros")
            separator
            total(viewModel.duration.durationText, "Tiempo")
        }
        .padding(.vertical, 14)
        .background(Colors.darkGreen, in: SketchShape(radius: 20, seed: 12, wobble: 1.6))
    }
    
    private var separator: some View
    {
        DashedLine()
            .stroke(Colors.beis.opacity(0.6), style: StrokeStyle(lineWidth: 1.5, dash: [5, 5]))
            .frame(width: 1, height: 52)
    }
    
    private func total(_ value: String, _ title: String) -> some View
    {
        VStack(spacing: 0)
        {
            Text(value).font(Fonts.hand(24)).lineLimit(1).minimumScaleFactor(0.6)
            Text(title).font(Fonts.Manrope.medium(12)).opacity(0.85)
        }
        .foregroundStyle(Colors.beis)
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
    
    private var points: some View
    {
        HStack(spacing: 12)
        {
            VStack(alignment: .leading, spacing: 0)
            {
                Text(viewModel.availablePoints, format: .number)
                    .font(Fonts.hand(40))
                    .foregroundStyle(Colors.darkGreen)
                
                Text("puntos disponibles")
                    .font(Fonts.Manrope.medium(14))
                    .foregroundStyle(Colors.green)
            }
            .accessibilityElement(children: .combine)
            
            Spacer(minLength: 0)
            
            VStack(alignment: .trailing, spacing: 6)
            {
                pointsLine("Ganados", viewModel.earnedPoints)
                pointsLine("Donados", viewModel.donatedPoints)
            }
        }
        .padding(16)
        .sketchCard(fill: Colors.softOrange, seed: 43)
    }
    
    private func pointsLine(_ title: String, _ value: Int) -> some View
    {
        HStack(spacing: 8)
        {
            Text(title).font(Fonts.Manrope.medium(14)).foregroundStyle(Colors.green)
            Text(value, format: .number).font(Fonts.Manrope.bold(16)).foregroundStyle(Colors.darkGreen)
        }
        .accessibilityElement(children: .combine)
    }
    
    // MARK: - History
    private var history: some View
    {
        LazyVStack(spacing: 14)
        {
            HStack(spacing: 14)
            {
                SketchOption(title: "Mis paseos", icon: Image("icn_paw_darkGreen"), isSelected: tab == .walks, seed: 2) { tab = .walks }
                SketchOption(title: "Donaciones", icon: Image(systemName: "heart.fill"), isSelected: tab == .donations, seed: 3) { tab = .donations }
            }
            .padding(.bottom, 4)
            
            switch tab
            {
            case .walks:
                if viewModel.walks.isEmpty
                {
                    DoodleMessage(image: "art_dog_walk", title: "Tu primer paseo te espera", message: "Aquí verás todos los perros que pasees.")
                    PrimaryButton(title: "Comenzar paseo", action: onWalk)
                }
                
                ForEach(viewModel.walks)
                {
                    walk in
                    row(walk.dog, walk.shelter) { WalkRow(walk: walk) }
                }
                
            case .donations:
                if viewModel.donations.isEmpty
                {
                    DoodleMessage(image: "art_dog_sit", title: "Aún no has donado", message: "Entra en la ficha de un perro para regalarle tus puntos.")
                }
                
                ForEach(viewModel.donations)
                {
                    donation in
                    row(donation.dog, donation.dog?.shelter) { DonationRow(donation: donation) }
                }
            }
        }
    }
    
    /// Al tocar una fila se abre la ficha del perro.
    private func row(_ dog: Dog?, _ shelter: Shelter?, @ViewBuilder content: () -> some View) -> some View
    {
        Button
        {
            if let dog, let shelter { selected = Selection(dog: dog, shelter: shelter) }
        }
        label: { content() }
        .buttonStyle(.plain)
    }
    
    // MARK: - Logout
    private var logoutButton: some View
    {
        Button("Cerrar sesión")
        {
            if walkSession.active == nil { isConfirmingLogout = true }
            else { alert = AppAlert(title: "Paseo en curso", message: "Termina o cancela tu paseo antes de cerrar sesión.") }
        }
        .font(Fonts.Manrope.bold(15))
        .foregroundStyle(Colors.gray)
        .underline()
        .disabled(isLoggingOut)
        .padding(.top, 8)
        .confirmationDialog("¿Cerrar sesión?", isPresented: $isConfirmingLogout, titleVisibility: .visible)
        {
            Button("Cerrar sesión", role: .destructive, action: logout)
        }
    }
    
    private func logout()
    {
        isLoggingOut = true
        
        Task
        {
            defer { isLoggingOut = false }
            
            do
            {
                try await AuthRequest.shared.logout()
                appSession.didLogout()
            }
            catch
            {
                print("ERROR LOGOUT:", error)
                alert = AppAlert(title: "Error", message: "No se pudo cerrar la sesión. Inténtalo de nuevo.")
            }
        }
    }
}

import SwiftUI

struct ProfileView: View
{
    private enum Tab: CaseIterable
    {
        case walks, favorites, achievements, donations
        
        var title: String
        {
            switch self
            {
            case .walks: tr("Mis paseos")
            case .favorites: tr("Favoritos")
            case .achievements: tr("Logros")
            case .donations: tr("Donaciones")
            }
        }
        
        var icon: String
        {
            switch self
            {
            case .walks: "pawprint.fill"
            case .favorites: "heart.fill"
            case .achievements: "medal.fill"
            case .donations: "gift.fill"
            }
        }
    }
    
    let viewModel: ProfileViewModel
    @Binding var isScrolled: Bool
    let onWalk: () -> Void
    
    @Environment(WalkSession.self) private var walkSession
    @Environment(Router.self) private var router
    
    @State private var tab: Tab = .walks
    @State private var walksPublic: Bool?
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
                    settings(profile)
                }
                else if viewModel.hasError
                {
                    DoodleMessage(image: .dogSearch, title: tr("Hemos perdido el rastro"), message: tr("No se pudo cargar tu perfil. Desliza hacia abajo para reintentar."))
                        .padding(.top, 40)
                }
                else
                {
                    ProgressView().tint(Colors.darkGreen).padding(.top, 120)
                }
                
                if viewModel.hasLoaded
                {
                    LogoutButton(blocked: walkSession.active == nil ? nil : AppAlert(title: tr("Paseo en curso"), message: tr("Termina o cancela tu paseo antes de cerrar sesión.")))
                        .padding(.top, 8)
                }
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
            
            ProfileIntro(city: profile.city, bio: profile.bio)
            
            if let date = profile.created_at
            {
                Text("En WalkPaws desde \(date.formatted(.dateTime.month(.wide).year().locale(AppLanguage.shared.locale)))")
                    .font(Fonts.Manrope.regular(13))
                    .foregroundStyle(Colors.gray)
                    .padding(.top, 4)
            }
            
            FollowCounts(counts: viewModel.counts) { kind in router.open { FollowListView(kind: kind) } }
                .padding(.top, 12)
            
            Button { router.open { EditProfileView(profile: profile, avatar: viewModel.avatar) { await viewModel.load() } } } label:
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
            total(viewModel.walks.count.formatted(.number.locale(AppLanguage.shared.locale)), viewModel.walks.count == 1 ? tr("Paseo") : tr("Paseos"))
            separator
            total((Double(viewModel.meters) / 1000).formatted(.number.precision(.fractionLength(1)).locale(AppLanguage.shared.locale)), tr("Kilómetros"))
            separator
            total(viewModel.duration.durationText, tr("Tiempo"))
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
                pointsLine(tr("Ganados"), viewModel.earnedPoints)
                pointsLine(tr("Donados"), viewModel.donatedPoints)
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
            ScrollView(.horizontal, showsIndicators: false)
            {
                HStack(spacing: 10)
                {
                    ForEach(Tab.allCases, id: \.self)
                    {
                        item in
                        Button { tab = item } label: { SketchChip(title: item.title, icon: item.icon, isOn: tab == item) }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(tab == item ? .isSelected : [])
                    }
                }
                .padding(.vertical, 2)
            }
            .scrollClipDisabled()
            .padding(.bottom, 4)
            
            switch tab
            {
            case .walks:
                if viewModel.walks.isEmpty
                {
                    DoodleMessage(image: .dogWalk, title: tr("Tu primer paseo te espera"), message: tr("Aquí verás todos los perros que pasees."))
                    PrimaryButton(title: tr("Comenzar paseo"), action: onWalk)
                }
                
                ForEach(viewModel.walks)
                {
                    walk in
                    row(walk.dog, walk.shelter) { WalkRow(walk: walk) }
                }
                
            case .favorites:
                if viewModel.favorites.isEmpty
                {
                    DoodleMessage(image: .dogSit, title: tr("Aún no tienes favoritos"), message: tr("Toca el corazón en la ficha de un perro para guardarlo aquí."))
                }
                
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible())], spacing: 14)
                {
                    ForEach(viewModel.favorites) { dog in row(dog, dog.shelter) { DogCard(dog: dog) } }
                }
                
            case .achievements:
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible())], spacing: 14)
                {
                    ForEach(Achievement.all(walks: viewModel.walks, donated: viewModel.donatedPoints)) { AchievementCard(achievement: $0) }
                }
                
            case .donations:
                if viewModel.donations.isEmpty
                {
                    DoodleMessage(image: .dogSit, title: tr("Aún no has donado"), message: tr("Entra en la ficha de un perro para regalarle tus puntos."))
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
            if let dog, let shelter { router.open(dog, shelter) }
        }
        label: { content() }
        .buttonStyle(.plain)
    }
    
    // MARK: - Settings
    private func settings(_ profile: Profile) -> some View
    {
        VStack(alignment: .leading, spacing: 14)
        {
            Text("Ajustes")
                .font(Fonts.hand(22))
                .foregroundStyle(Colors.darkGreen)
                .accessibilityAddTraits(.isHeader)
            
            Toggle(isOn: Binding(get: { walksPublic ?? profile.walks_public }, set: setWalksPublic))
            {
                VStack(alignment: .leading, spacing: 2)
                {
                    Text("Paseos públicos").font(Fonts.Manrope.bold(16)).foregroundStyle(Colors.darkGreen)
                    
                    Text("Los demás verán en tu perfil a quién paseas, dónde y cuándo. El recorrido no se muestra.")
                        .font(Fonts.Manrope.medium(13))
                        .foregroundStyle(Colors.gray)
                }
            }
            .tint(Colors.orange)
            .disabled(walksPublic != nil)
            
            LanguageRow()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .sketchCard(seed: 47)
    }
    
    /// El interruptor cambia al momento y vuelve atrás si no se pudo guardar.
    private func setWalksPublic(_ isPublic: Bool)
    {
        walksPublic = isPublic
        
        Task
        {
            defer { walksPublic = nil }
            
            do { try await viewModel.setWalksPublic(isPublic) }
            catch
            {
                print("ERROR WALKS PUBLIC:", error)
                alert = AppAlert(title: tr("No se pudo guardar"), message: tr("Revisa tu conexión e inténtalo de nuevo."))
            }
        }
    }
}

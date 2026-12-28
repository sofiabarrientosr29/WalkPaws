import SwiftUI

struct DogDetailView: View
{
    @State private var dog: Dog
    let shelter: Shelter
    
    @Environment(WalkSession.self) private var session
    @Environment(AppSession.self) private var appSession
    @Environment(Router.self) private var router
    @Environment(\.openURL) private var openURL
    
    @State private var page = 0
    @State private var rating: Double?
    @State private var hasWalked = false
    @State private var isFavorite = false
    @State private var payout: OperationPayout?
    
    init(dog: Dog, shelter: Shelter)
    {
        _dog = State(initialValue: dog)
        self.shelter = shelter
    }
    
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 20)
            {
                gallery
                header
                facts
                pointsCard
                
                if !dog.personality.isEmpty
                {
                    DetailSection(title: tr("Su personalidad"))
                    {
                        FlowLayout
                        {
                            ForEach(dog.personality, id: \.self)
                            {
                                Text($0)
                                    .font(Fonts.Manrope.bold(14))
                                    .foregroundStyle(Colors.darkGreen)
                                    .padding(.horizontal, 14)
                                    .frame(height: 34)
                                    .sketchCard(fill: Colors.softOrange, lineWidth: 1.4, radius: 17, seed: UInt64($0.count), offset: 2)
                            }
                        }
                    }
                }
                
                if let description = dog.description
                {
                    DetailSection(title: tr("Conoce a \(dog.name)")) { text(description) }
                }
                
                if let tips = dog.walk_tips
                {
                    DetailSection(title: tr("Consejos para el paseo"))
                    {
                        HStack(alignment: .top, spacing: 10)
                        {
                            Image("icn_paw_darkGreen").resizable().scaledToFit().frame(width: 20, height: 20).accessibilityHidden(true)
                            text(tips)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .sketchCard(fill: Colors.softYellow, seed: 27)
                    }
                }
                
                ReviewsSection(
                    subject: .dog(dog.id),
                    name: dog.name,
                    lockedMessage: hasWalked ? nil : tr("Podrás opinar después de pasear juntos.")
                )
                {
                    rating = $0.isEmpty ? nil : Double($0.map(\.rating).reduce(0, +)) / Double($0.count)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { if !appSession.isShelter { walkBar } }
        .detailScreen
        {
            if !appSession.isShelter
            {
                Button(action: toggleFavorite) { CircleIcon(systemName: isFavorite ? "heart.fill" : "heart", fill: isFavorite ? Colors.softOrange : .white) }
                    .buttonStyle(.plain)
                    .symbolEffect(.bounce, value: isFavorite)
                    .accessibilityLabel(isFavorite ? "Quitar de favoritos" : "Añadir a favoritos")
            }
        }
        .onAppear { if dog.canWalk, !appSession.isShelter { session.watch() } }
        .onDisappear { if dog.canWalk, !appSession.isShelter { session.unwatch() } }
        .task
        {
            // Al volver de donar se ve lo nuevo.
            if let fresh = try? await DogRequest.shared.getDog(dog.id) { withAnimation { dog = fresh } }
            if dog.operation_collected_at != nil { payout = try? await ShelterAccountRequest.shared.getPayouts(dogId: dog.id).first }
            if let favorite = try? await DogRequest.shared.isFavorite(dog.id) { isFavorite = favorite }
            hasWalked = ((try? await WalkRequest.shared.getCompletedWalks(dogId: dog.id)) ?? []).isEmpty == false
        }
    }
    
    // MARK: - Sections
    private var gallery: some View
    {
        TabView(selection: $page)
        {
            ForEach(0..<DogPhoto.count(dog), id: \.self) { DogPhoto(dog: dog, index: $0).tag($0) }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .frame(height: 280)
        .clipShape(SketchShape(radius: 22, seed: 14))
        .overlay { SketchShape(radius: 22, seed: 14).stroke(Colors.darkGreen, lineWidth: 2) }
        .overlay(alignment: .bottom)
        {
            HStack(spacing: 7)
            {
                ForEach(0..<DogPhoto.count(dog), id: \.self)
                {
                    Circle()
                        .fill($0 == page ? Colors.darkGreen : Colors.beis)
                        .stroke(Colors.darkGreen, lineWidth: 1.2)
                        .frame(width: 9, height: 9)
                }
            }
            .padding(.bottom, 14)
            .opacity(DogPhoto.count(dog) > 1 ? 1 : 0)
            .accessibilityHidden(true)
        }
    }
    
    private var header: some View
    {
        HStack(alignment: .top)
        {
            VStack(alignment: .leading, spacing: 4)
            {
                Text(dog.name)
                    .font(Fonts.hand(32))
                    .foregroundStyle(Colors.darkGreen)
                    .accessibilityAddTraits(.isHeader)
                
                Text("\(dog.breed) · \(dog.sexText)")
                    .font(Fonts.Manrope.medium(15))
                    .foregroundStyle(Colors.green)
                
                HStack(spacing: 3)
                {
                    Image("icn_location").resizable().scaledToFit().frame(width: 15, height: 15).accessibilityHidden(true)
                    Text(shelter.name).font(Fonts.Manrope.medium(14)).foregroundStyle(Colors.gray)
                }
            }
            
            Spacer(minLength: 8)
            
            VStack(alignment: .trailing, spacing: 8)
            {
                DogStatusLabel(dog: dog)
                
                if let rating
                {
                    HStack(spacing: 4)
                    {
                        Image("icn_star").resizable().scaledToFit().frame(width: 15, height: 15).accessibilityHidden(true)
                        Text(rating, format: .number.precision(.fractionLength(1))).font(Fonts.Manrope.bold(15))
                    }
                    .foregroundStyle(Colors.darkGreen)
                }
            }
            .padding(.top, 8)
        }
    }
    
    private var facts: some View
    {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible())], spacing: 12)
        {
            if let age = dog.ageText { fact(tr("Edad"), age, icon: "hourglass") }
            if let birthday = dog.birthdayText { fact(tr("Cumpleaños"), birthday, icon: "birthday.cake") }
            fact(tr("Tamaño"), dog.sizeText, icon: "ruler")
            fact(tr("Energía"), dog.energyText, icon: "bolt")
            fact(tr("Paseos"), dog.walks_count.formatted(.number.locale(AppLanguage.shared.locale)), icon: "pawprint")
            fact(tr("Último paseo"), dog.last_walk_at.map { $0.formatted(.dateTime.day().month().locale(AppLanguage.shared.locale)) } ?? tr("Ninguno aún"), icon: "clock")
        }
    }
    
    @ViewBuilder
    private var pointsCard: some View
    {
        if let title = dog.operation_title, let cost = dog.operation_cost
        {
            OperationCard(title: title, raised: dog.operation_raised, cost: cost, payout: payout, onDonate: donateAction)
        }
        else
        {
            HStack(spacing: 12)
            {
                VStack(alignment: .leading, spacing: 0)
                {
                    Text(dog.points_received, format: .number)
                        .font(Fonts.hand(30))
                        .foregroundStyle(Colors.darkGreen)
                        .contentTransition(.numericText())
                    
                    Text(dog.points_received == 1 ? "punto recibido" : "puntos recibidos")
                        .font(Fonts.Manrope.medium(13))
                        .foregroundStyle(Colors.green)
                }
                .accessibilityElement(children: .combine)
                
                Spacer(minLength: 0)
                if !appSession.isShelter { DonateButton(action: donate) }
            }
            .padding(16)
            .sketchCard(fill: Colors.softOrange, seed: 31)
        }
    }
    
    /// Un refugio ve la recaudación, pero no dona.
    private var donateAction: (() -> Void)?
    {
        if appSession.isShelter { return nil }
        return { donate() }
    }
    
    private func donate()
    {
        router.open { DonatePointsView(dog: dog) }
    }
    
    private func toggleFavorite()
    {
        let wasFavorite = isFavorite
        isFavorite.toggle()
        
        Task
        {
            do { try await DogRequest.shared.setFavorite(!wasFavorite, dog.id) }
            catch
            {
                print("ERROR FAVORITE:", error)
                isFavorite = wasFavorite
            }
        }
    }
    
    private func fact(_ title: String, _ value: String, icon: String) -> some View
    {
        HStack(spacing: 10)
        {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Colors.orange)
                .frame(width: 24)
                .accessibilityHidden(true)
            
            VStack(alignment: .leading, spacing: 1)
            {
                Text(title).font(Fonts.Manrope.medium(12)).foregroundStyle(Colors.gray)
                Text(value).font(Fonts.Manrope.bold(15)).foregroundStyle(Colors.darkGreen)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            
            Spacer(minLength: 0)
        }
        .padding(12)
        .sketchCard(lineWidth: 1.4, seed: UInt64(title.count + 50), offset: 2)
        .accessibilityElement(children: .combine)
    }
    
    private func text(_ value: String) -> some View
    {
        Text(value)
            .font(Fonts.Manrope.medium(15))
            .foregroundStyle(Colors.green)
    }
    
    // MARK: - Walk
    /// Explica qué falta para poder empezar, o deja empezar.
    private var walkBar: some View
    {
        VStack(spacing: 10)
        {
            if !dog.canWalk
            {
                hint(dog.isWalking ? tr("\(dog.name) está de paseo ahora mismo.") : dog.status_note ?? tr("\(dog.name) no puede salir a pasear ahora."))
            }
            else if session.active != nil
            {
                hint(tr("Ya tienes un paseo en curso."))
            }
            else if session.isDenied
            {
                LocationNotice(message: tr("Activa la ubicación para poder pasear."))
            }
            else if session.isImprecise
            {
                LocationNotice(message: tr("Activa la ubicación exacta para poder pasear."))
            }
            else if session.isNear(shelter)
            {
                PrimaryButton(title: tr("Pasear a \(dog.name)"), isLoading: session.isBusy) { Task { await session.start(dog) } }
            }
            else if let distance = session.distance(to: shelter)
            {
                hint(tr("Estás a \(distance.distanceText). Acércate al refugio para empezar."))
                
                if let url = shelter.directionsURL
                {
                    PrimaryButton(title: tr("Cómo llegar")) { openURL(url) }
                }
            }
            else
            {
                HStack(spacing: 10)
                {
                    ProgressView().tint(Colors.darkGreen)
                    hint(tr("Buscando tu ubicación…"))
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 20)
        .padding(.top, 14)
        .padding(.bottom, 8)
        .background { Colors.beis.ignoresSafeArea(edges: .bottom) }
        .overlay(alignment: .top) { Colors.leaf.frame(height: 1) }
    }
    
    private func hint(_ text: String) -> some View
    {
        Text(text)
            .font(Fonts.Manrope.bold(14))
            .foregroundStyle(Colors.darkGreen)
            .multilineTextAlignment(.center)
    }
}

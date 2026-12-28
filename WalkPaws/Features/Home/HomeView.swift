import SwiftUI

struct HomeView: View
{
    let viewModel: HomeViewModel
    @Binding var isScrolled: Bool
    let onSearch: (SearchType, ShelterFilter?) -> Void
    let onWalk: () -> Void
    
    @Environment(WalkSession.self) private var session
    @Environment(Router.self) private var router
    @Environment(VisitStore.self) private var visits
    
    var body: some View
    {
        ScrollView
        {
            VStack(spacing: 24)
            {
                hero
                
                Group
                {
                    QuickActions(onSearch: onSearch)
                    walkCard
                    stats
                }
                .padding(.horizontal, 20)
                
                if !viewModel.operationDogs.isEmpty { operations }
                featured
            }
            .padding(.bottom, 28)
        }
        .refreshable { await load() }
        .onScrollGeometryChange(for: Bool.self, of: { $0.contentOffset.y > 0 }) { isScrolled = $1 }
        .task { await load() }
    }
    
    private func load() async
    {
        async let calendar: Void = visits.load()
        await viewModel.load()
        await calendar
    }
    
    // MARK: - Sections
    private var hero: some View
    {
        VStack(alignment: .leading, spacing: 2)
        {
            Text(viewModel.firstName.map { "¡Hola, \($0)!" } ?? "¡Hola!")
                .font(Fonts.hand(34))
                .foregroundStyle(Colors.darkGreen)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.horizontal, 20)
                .accessibilityAddTraits(.isHeader)
            
            Text("Juntos hacemos su día mejor")
                .font(Fonts.Manrope.medium(16))
                .foregroundStyle(Colors.green)
                .padding(.horizontal, 20)
            
            HomeCalendar()
                .padding(.horizontal, 20)
                .padding(.top, 14)
        }
        .padding(.top, 8)
    }
    
    private var walkCard: some View
    {
        Button(action: onWalk)
        {
            HStack(spacing: 8)
            {
                VStack(alignment: .leading, spacing: 4)
                {
                    Text(session.active == nil ? "Comenzar paseo" : "Paseo en curso")
                        .font(Fonts.hand(22))
                        .foregroundStyle(Colors.darkGreen)
                    
                    Text(session.active.map { "\($0.dog.name) está paseando contigo" } ?? "Elige refugio, elige perro y a caminar")
                        .font(Fonts.Manrope.medium(14))
                        .foregroundStyle(Colors.green)
                    
                    Image(systemName: "arrow.right")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Colors.beis)
                        .frame(width: 36, height: 36)
                        .background(Colors.orange, in: SketchShape(radius: 18, seed: 3))
                        .padding(.top, 4)
                        .accessibilityHidden(true)
                }
                .multilineTextAlignment(.leading)
                
                Spacer(minLength: 0)
                
                DoodleArt(.leash).frame(width: 122)
            }
            .padding(16)
            .sketchCard(fill: Colors.softOrange, seed: 21)
        }
        .buttonStyle(.plain)
    }
    
    private var stats: some View
    {
        HStack(spacing: 0)
        {
            stat(viewModel.points, tr("Tus\npuntos"))
            
            DashedLine()
                .stroke(Colors.lightGreenFooter, style: StrokeStyle(lineWidth: 1.5, dash: [5, 5]))
                .frame(width: 1, height: 60)
            
            stat(viewModel.walks.count, tr("Paseos\nrealizados"))
            
            DoodleArt(.dogSit).frame(height: 100)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 10)
        .sketchCard(fill: Colors.superLightGreen, seed: 33)
    }
    
    private func stat(_ value: Int, _ title: String) -> some View
    {
        VStack(spacing: 0)
        {
            Text(value, format: .number)
                .font(Fonts.hand(32))
                .foregroundStyle(Colors.darkGreen)
                .contentTransition(.numericText())
            
            Text(title)
                .font(Fonts.Manrope.medium(13))
                .foregroundStyle(Colors.green)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
    
    private var operations: some View
    {
        VStack(alignment: .leading, spacing: 10)
        {
            Text("Necesitan tu ayuda")
                .font(Fonts.hand(23))
                .foregroundStyle(Colors.darkGreen)
                .accessibilityAddTraits(.isHeader)
                .padding(.horizontal, 20)
            
            dogRow(viewModel.operationDogs)
        }
    }
    
    private func dogRow(_ dogs: [Dog]) -> some View
    {
        ScrollView(.horizontal, showsIndicators: false)
        {
            HStack(spacing: 14)
            {
                ForEach(dogs)
                {
                    dog in
                    Button { if let shelter = dog.shelter { router.open(dog, shelter) } } label: { DogCard(dog: dog).frame(width: 172) }
                        .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 5)
        }
    }
    
    private var featured: some View
    {
        VStack(alignment: .leading, spacing: 10)
        {
            HStack(alignment: .firstTextBaseline)
            {
                Text("¡Te están esperando!")
                    .font(Fonts.hand(23))
                    .accessibilityAddTraits(.isHeader)
                
                Spacer()
                
                Button("Ver todos") { onSearch(.dogs, nil) }
                    .font(Fonts.Manrope.bold(14))
                    .underline()
            }
            .foregroundStyle(Colors.darkGreen)
            .padding(.horizontal, 20)
            
            if viewModel.dogs.isEmpty
            {
                featuredPlaceholder.frame(maxWidth: .infinity, minHeight: 120)
            }
            else
            {
                dogRow(viewModel.dogs)
            }
        }
    }
    
    @ViewBuilder
    private var featuredPlaceholder: some View
    {
        if !viewModel.hasLoaded
        {
            ProgressView().tint(Colors.darkGreen)
        }
        else
        {
            Text(viewModel.hasError ? "No se pudieron cargar los perros. Desliza hacia abajo para reintentar." : "Ahora mismo no hay perros esperando.")
                .font(Fonts.Manrope.medium(15))
                .foregroundStyle(Colors.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
        }
    }
}

import SwiftUI

/// Todos los paseos de los perros del refugio.
struct ShelterWalksView: View
{
    @Environment(ShelterStore.self) private var store
    @Environment(VisitStore.self) private var visits
    @Environment(Router.self) private var router
    
    @State private var dogId: UUID?
    
    private var walks: [ShelterWalk] { store.walks.filter { dogId == nil || $0.dog_id == dogId } }
    
    var body: some View
    {
        let ongoing = walks.filter(\.isOngoing), past = walks.filter { !$0.isOngoing }
        
        VStack(alignment: .leading, spacing: 16)
        {
            HStack
            {
                Text("Paseos").font(Fonts.hand(28)).foregroundStyle(Colors.darkGreen).accessibilityAddTraits(.isHeader)
                Spacer()
                
                Menu
                {
                    Picker("Perro", selection: $dogId)
                    {
                        Text("Todos los perros").tag(UUID?.none)
                        ForEach(store.dogs) { Text(verbatim: $0.name).tag(UUID?.some($0.id)) }
                    }
                }
                label: { SketchChip(title: dogId.flatMap(store.dog)?.name ?? tr("Todos los perros"), icon: "chevron.down", isOn: dogId != nil) }
            }
            
            agenda
            
            if walks.isEmpty
            {
                DoodleMessage(image: .dogWalk, title: tr("Aún no hay paseos"), message: tr("Aquí verás quién pasea a tus perros, cuándo y cuánto."))
                    .frame(maxWidth: .infinity)
                    .padding(.top, 20)
            }
            
            if !ongoing.isEmpty { DetailSection(title: tr("De paseo ahora")) { ForEach(ongoing) { ShelterWalkRow(walk: $0) } } }
            
            if !past.isEmpty
            {
                DetailSection(title: tr("Historial"))
                {
                    LazyVStack(spacing: 12) { ForEach(past) { ShelterWalkRow(walk: $0) } }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var agenda: some View
    {
        let count = visits.unanswered.count
        
        return Button { router.open { ShelterAgendaView() } } label:
        {
            HStack(spacing: 14)
            {
                Image(systemName: "calendar").font(.system(size: 26, weight: .semibold)).foregroundStyle(Colors.orange)
                
                VStack(alignment: .leading, spacing: 1)
                {
                    Text("Agenda de paseos").font(Fonts.hand(20)).foregroundStyle(Colors.darkGreen)
                    
                    Text(count == 0 ? tr("Visitas y paseos, día a día") : count == 1 ? tr("1 visita por aprobar") : tr("\(count) visitas por aprobar"))
                        .font(Fonts.Manrope.medium(14))
                        .foregroundStyle(Colors.green)
                }
                
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.system(size: 14, weight: .bold)).foregroundStyle(Colors.darkGreen)
            }
            .padding(16)
            .sketchCard(fill: count == 0 ? .white : Colors.softYellow, seed: 24)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
}

struct ShelterWalkRow: View
{
    let walk: ShelterWalk
    var showsDog = true
    
    @Environment(ShelterStore.self) private var store
    @Environment(Router.self) private var router
    
    var body: some View
    {
        let walker = store.walkers[walk.user_id]
        
        Button { if let walker { router.open(walker) } } label:
        {
            VStack(spacing: 12)
            {
                HStack(spacing: 12)
                {
                    if showsDog, let dog = store.dog(walk.dog_id) { DogPortrait(dog: dog, size: 52) }
                    else { UserAvatar(name: walker?.name ?? "?", url: walker?.avatar_path.flatMap { store.avatarURLs[$0] }, size: 44) }
                    
                    VStack(alignment: .leading, spacing: 1)
                    {
                        if showsDog, let dog = store.dog(walk.dog_id) { Text(dog.name).font(Fonts.hand(18)).foregroundStyle(Colors.darkGreen) }
                        
                        Text(walker?.name ?? tr("Paseador"))
                            .font(showsDog ? Fonts.Manrope.medium(14) : Fonts.hand(17))
                            .foregroundStyle(showsDog ? Colors.green : Colors.darkGreen)
                        
                        Text(walk.started_at, format: .dateTime.day().month(.wide).hour().minute()).font(Fonts.Manrope.regular(12)).foregroundStyle(Colors.gray)
                    }
                    .lineLimit(1)
                    
                    Spacer(minLength: 0)
                }
                
                if walk.isOngoing
                {
                    HStack(spacing: 6)
                    {
                        Image(systemName: "figure.walk").foregroundStyle(Colors.orange)
                        Text("De paseo desde hace \(walk.duration.durationText)").foregroundStyle(Colors.darkGreen)
                    }
                    .font(Fonts.Manrope.bold(14))
                    .frame(maxWidth: .infinity)
                    .frame(height: 34)
                    .background(Colors.softYellow, in: .capsule)
                }
                else if walk.status == .completed { WalkFacts(meters: walk.distance_m, duration: walk.duration) }
                else { Text("No se registró el final").font(Fonts.Manrope.medium(13)).foregroundStyle(Colors.gray).frame(maxWidth: .infinity, alignment: .leading) }
            }
            .padding(12)
            .sketchCard(seed: UInt64(walk.distance_m % 40 + 12))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

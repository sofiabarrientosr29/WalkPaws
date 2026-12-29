import SwiftUI

/// Todos los paseos de los perros del refugio.
struct ShelterWalksScreen: View
{
    @StateObject var viewModel = ShelterWalksViewModel()
    @Binding var isScrolled: Bool
    
    
    // MARK: - Body
    var body: some View
    {
        ShelterSectionScreen(viewModel: viewModel, isScrolled: $isScrolled)
        {
            ShelterWalksView(
                state: viewModel.state,
                onAgenda: viewModel.openAgenda,
                onWalker: viewModel.openProfile
            )
        }
    }
}


struct ShelterWalksView: View
{
    @ObservedObject var state: ShelterWalksState
    var onAgenda: () -> Void = {}
    var onWalker: (PublicProfile) -> Void = { _ in }
    
    
    // MARK: - Body
    var body: some View
    {
        let ongoing = state.walks.filter(\.isOngoing), past = state.walks.filter { !$0.isOngoing }
        
        VStack(alignment: .leading, spacing: 16)
        {
            HStack
            {
                Text(.walks).style(Styles.title3).accessibilityAddTraits(.isHeader)
                Spacer()
                
                Menu
                {
                    Picker(.dog, selection: $state.dogId)
                    {
                        Text(.allDogs).tag(UUID?.none)
                        ForEach(state.store.dogs) { Text(verbatim: $0.name).tag(UUID?.some($0.id)) }
                    }
                }
                label: { SketchChip(title: state.dogId.flatMap(state.store.dog).map { .text($0.name) } ?? .allDogs, icon: "chevron.down", isOn: state.dogId != nil) }
            }
            
            agenda
            
            if state.walks.isEmpty
            {
                DoodleMessage(image: .dogWalk, title: .noWalksYet, message: .shelterWalksHere)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 20)
            }
            
            if !ongoing.isEmpty { DetailSection(title: .walkingNow) { ForEach(ongoing) { ShelterWalkRow(walk: $0, onWalker: onWalker) } } }
            
            if !past.isEmpty
            {
                DetailSection(title: .history)
                {
                    LazyVStack(spacing: 12) { ForEach(past) { ShelterWalkRow(walk: $0, onWalker: onWalker) } }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var agenda: some View
    {
        let count = state.visits.unanswered.count
        
        return Button(action: onAgenda)
        {
            HStack(spacing: 14)
            {
                Image(systemName: "calendar").font(.system(size: 26, weight: .semibold)).foregroundStyle(Colors.orange)
                
                VStack(alignment: .leading, spacing: 1)
                {
                    Text(.walkPlanner).style(Styles.card)
                    
                    Text(count == 0 ? .dayByDay : count == 1 ? .oneVisitToApprove : .visitsToApprove(count))
                        .style(Styles.text3)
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


// MARK: - Preview
#Preview { ShelterWalksView(state: ShelterWalksState()) }

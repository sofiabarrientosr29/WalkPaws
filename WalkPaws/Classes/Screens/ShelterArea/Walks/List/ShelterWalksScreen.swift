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
                onWalk: viewModel.openWalk
            )
        }
    }
}


struct ShelterWalksView: View
{
    @ObservedObject var state: ShelterWalksState
    var onAgenda: () -> Void = {}
    var onWalk: (ShelterWalk) -> Void = { _ in }
    
    
    // MARK: - Body
    var body: some View
    {
        let ongoing = state.walks.filter(\.isOngoing), past = state.walks.filter { !$0.isOngoing }
        
        VStack(alignment: .leading, spacing: 16)
        {
            Text(.walks).style(Styles.title3).accessibilityAddTraits(.isHeader)
            
            agenda
            WalkDogSearch(state: state)
            
            if state.walks.isEmpty
            {
                DoodleMessage(image: .dogWalk, title: .noWalksYet, message: .shelterWalksHere)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 20)
            }
            
            if !ongoing.isEmpty { DetailSection(title: .walkingNow) { ForEach(ongoing) { ShelterWalkRow(walk: $0, onWalk: onWalk) } } }
            
            if !past.isEmpty
            {
                DetailSection(title: .history)
                {
                    LazyVStack(spacing: 12) { ForEach(past) { ShelterWalkRow(walk: $0, onWalk: onWalk) } }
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
                Image(.icnCalendar).iconSize(34).foregroundStyle(Colors.orange)
                
                VStack(alignment: .leading, spacing: 1)
                {
                    Text(.walkPlanner).style(Styles.card)
                    
                    Text(count == 0 ? .dayByDay : count == 1 ? .oneVisitToApprove : .visitsToApprove(count))
                        .style(Styles.text3)
                }
                
                Spacer(minLength: 0)
                Image(.icnChevronRight).iconSize(18).foregroundStyle(Colors.darkGreen)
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

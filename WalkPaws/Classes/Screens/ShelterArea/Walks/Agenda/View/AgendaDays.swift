import SwiftUI

struct AgendaDays: View
{
    @ObservedObject var state: ShelterAgendaState
    let onVisit: (Visit) -> Void
    let onWalker: (PublicProfile) -> Void
    
    var body: some View
    {
        let list = state.shownDays.filter { !state.visits.visits(on: $0).isEmpty || !state.walks(on: $0).isEmpty }
        
        if list.isEmpty
        {
            DoodleMessage(
                image: .leash,
                title: state.showsWeek ? .nothingThisWeek : .nothingForThisDay,
                message: state.day < state.today ? .noVisitsOrWalks : .visitsHere
            )
            .frame(maxWidth: .infinity)
        }
        
        ForEach(list, id: \.self)
        {
            date in
            DetailSection(title: .text(date.dayTitle))
            {
                VStack(spacing: 12)
                {
                    ForEach(state.visits.visits(on: date)) { VisitRow(visit: $0, onOpen: onVisit) }
                    ForEach(state.walks(on: date)) { ShelterWalkRow(walk: $0, onWalker: onWalker) }
                }
            }
        }
    }
}

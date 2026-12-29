import SwiftUI

struct AgendaPending: View
{
    @ObservedObject var state: ShelterAgendaState
    let onVisit: (Visit) -> Void
    
    var body: some View
    {
        let list = state.visits.unanswered
        
        if !list.isEmpty
        {
            DetailSection(title: .toApproveCount(list.count))
            {
                VStack(spacing: 12) { ForEach(state.showsAllPending ? list : Array(list.prefix(state.shortCount))) { VisitRow(visit: $0, showsDay: true, onOpen: onVisit) } }
                
                if list.count > state.shortCount
                {
                    Button(state.showsAllPending ? .showLess : .showAll) { withAnimation(.snappy) { state.showsAllPending.toggle() } }
                        .font(Fonts.Manrope.bold(15))
                        .foregroundStyle(Colors.green)
                        .underline()
                        .frame(maxWidth: .infinity)
                        .padding(.top, 4)
                }
            }
        }
    }
}

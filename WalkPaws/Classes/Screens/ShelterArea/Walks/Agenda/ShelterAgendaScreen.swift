import SwiftUI

/// Agenda del refugio: las visitas por aprobar y los paseos hechos, por días o por semanas.
struct ShelterAgendaScreen: View
{
    @StateObject var viewModel = ShelterAgendaViewModel()
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            ShelterAgendaView(
                state: viewModel.state,
                onDay: viewModel.select,
                onVisit: viewModel.openVisit,
                onWalker: viewModel.openProfile,
                onRefresh: viewModel.load
            )
        }
        .task { await viewModel.load() }
    }
}


struct ShelterAgendaView: View
{
    @ObservedObject var state: ShelterAgendaState
    var onDay: (Date, Bool) -> Void = { _, _ in }
    var onVisit: (Visit) -> Void = { _ in }
    var onWalker: (PublicProfile) -> Void = { _ in }
    var onRefresh: () async -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 22)
            {
                AgendaPending(state: state, onVisit: onVisit)
                
                CalendarHeader(
                    day: state.day,
                    showsMonth: state.showsMonth,
                    highlightsDay: !state.showsWeek,
                    isMarked: state.visits.hasVisits,
                    isDone: { !state.walks(on: $0).isEmpty },
                    onSelect: { onDay($0, false) },
                    onWeek: { onDay($0, state.showsWeek) }
                )
                
                AgendaShortcuts(state: state, onDay: onDay)
                AgendaSummary(state: state)
                AgendaDays(state: state, onVisit: onVisit, onWalker: onWalker)
                confirmed
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .refreshable { await onRefresh() }
        .detailScreen { MonthToggle(showsMonth: $state.showsMonth) }
    }
    
    // MARK: - Días
    /// Las aceptadas que caen fuera de los días que se están viendo.
    @ViewBuilder
    private var confirmed: some View
    {
        let list = state.visits.upcoming.filter { visit in visit.status == .accepted && !state.shownDays.contains { state.calendar.isDate(visit.startsAt, inSameDayAs: $0) } }
        
        if !list.isEmpty
        {
            DetailSection(title: .upcomingVisits) { VStack(spacing: 12) { ForEach(list) { VisitRow(visit: $0, showsDay: true, onOpen: onVisit) } } }
        }
    }
}


// MARK: - Preview
#Preview { ShelterAgendaView(state: ShelterAgendaState()) }

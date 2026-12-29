import SwiftUI

/// Calendario por semanas con el horario del día elegido.
struct CalendarScreen: View
{
    @StateObject var viewModel: CalendarViewModel
    
    
    // MARK: - Init
    init(day: Date = .now)
    {
        _viewModel = StateObject(wrappedValue: CalendarViewModel(day: day))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            CalendarView(
                state: viewModel.state,
                onDay: viewModel.select,
                onVisit: viewModel.openVisit,
                onPropose: viewModel.propose,
                onRefresh: viewModel.load
            )
        }
        .task { await viewModel.load() }
    }
}


struct CalendarView: View
{
    @ObservedObject var state: CalendarState
    var onDay: (Date) -> Void = { _ in }
    var onVisit: (Visit) -> Void = { _ in }
    var onPropose: () -> Void = {}
    var onRefresh: () async -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 20)
            {
                CalendarHeader(day: state.day, showsMonth: state.showsMonth, isMarked: state.store.hasVisits, onSelect: onDay)
                
                DetailSection(title: .text(state.day.dayTitle)) { schedule }
                
                if !state.others.isEmpty
                {
                    DetailSection(title: .upcomingVisits) { VStack(spacing: 12) { ForEach(state.others) { VisitRow(visit: $0, showsDay: true, onOpen: onVisit) } } }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .refreshable { await onRefresh() }
        .safeAreaInset(edge: .bottom, spacing: 0)
        {
            if state.canPropose
            {
                PrimaryButton(title: .requestAVisit) { onPropose() }
                    .padding(.horizontal, 28)
                    .padding(.vertical, 10)
                    .background { Colors.beis.ignoresSafeArea(edges: .bottom) }
            }
        }
        .detailScreen { MonthToggle(showsMonth: $state.showsMonth) }
    }
    
    @ViewBuilder
    private var schedule: some View
    {
        if !state.visits.isEmpty { VStack(spacing: 12) { ForEach(state.visits) { VisitRow(visit: $0, onOpen: onVisit) } } }
        else if !state.store.hasLoaded
        {
            if state.store.hasError
            {
                DoodleMessage(image: .dogSearch, title: .couldntLoad, message: .checkConnection).frame(maxWidth: .infinity)
                PrimaryButton(title: .tryAgain) { Task { await onRefresh() } }
            }
            else { ProgressView().tint(Colors.darkGreen).frame(maxWidth: .infinity, minHeight: 120) }
        }
        else
        {
            DoodleMessage(
                image: .leash,
                title: .nothingForThisDay,
                message: state.canPropose ? .tellShelterYouWantWalk : .pickAnotherDay
            )
            .frame(maxWidth: .infinity)
        }
    }
}


// MARK: - Preview
#Preview { CalendarView(state: CalendarState()) }

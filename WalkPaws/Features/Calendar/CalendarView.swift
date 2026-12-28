import SwiftUI

/// Calendario por semanas con el horario del día elegido.
struct CalendarView: View
{
    @State private var day: Date
    @State private var showsMonth = false
    
    @Environment(VisitStore.self) private var store
    @Environment(Router.self) private var router
    
    private let calendar = Calendar.current
    
    init(day: Date = .now)
    {
        _day = State(initialValue: Calendar.current.startOfDay(for: day))
    }
    
    private var canPropose: Bool
    {
        guard let last = calendar.date(byAdding: .day, value: VisitRequest.maxDays, to: .now) else { return false }
        return day >= calendar.startOfDay(for: .now) && day <= last
    }
    
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 20)
            {
                CalendarHeader(day: day, showsMonth: showsMonth, isMarked: store.hasVisits, onSelect: select)
                
                DetailSection(title: day.dayTitle) { schedule }
                
                if !others.isEmpty
                {
                    DetailSection(title: tr("Próximas visitas")) { VStack(spacing: 12) { ForEach(others) { VisitRow(visit: $0, showsDay: true) } } }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .refreshable { await store.load() }
        .safeAreaInset(edge: .bottom, spacing: 0)
        {
            if canPropose
            {
                PrimaryButton(title: tr("Proponer una visita")) { router.open { VisitEditorView(day: day) } }
                    .padding(.horizontal, 28)
                    .padding(.vertical, 10)
                    .background { Colors.beis.ignoresSafeArea(edges: .bottom) }
            }
        }
        .detailScreen { MonthToggle(showsMonth: $showsMonth) }
        .task { await store.load() }
    }
    
    // MARK: - Horario
    private var visits: [Visit] { store.visits(on: day) }
    private var others: [Visit] { store.upcoming.filter { !calendar.isDate($0.starts_at, inSameDayAs: day) } }
    
    @ViewBuilder
    private var schedule: some View
    {
        if !visits.isEmpty { VStack(spacing: 12) { ForEach(visits) { VisitRow(visit: $0) } } }
        else if !store.hasLoaded
        {
            if store.hasError
            {
                DoodleMessage(image: .dogSearch, title: tr("No se pudo cargar"), message: tr("Revisa tu conexión e inténtalo de nuevo.")).frame(maxWidth: .infinity)
                PrimaryButton(title: tr("Reintentar")) { Task { await store.load() } }
            }
            else { ProgressView().tint(Colors.darkGreen).frame(maxWidth: .infinity, minHeight: 120) }
        }
        else
        {
            DoodleMessage(
                image: .leash,
                title: tr("Nada para este día"),
                message: canPropose ? tr("Dile a un refugio que te gustaría ir a pasear.") : tr("Elige otro día para ver o proponer visitas.")
            )
            .frame(maxWidth: .infinity)
        }
    }
    
    private func select(_ date: Date)
    {
        withAnimation(.snappy) { day = calendar.startOfDay(for: date) }
    }
}

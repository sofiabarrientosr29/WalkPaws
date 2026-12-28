import SwiftUI

/// Agenda del refugio: las visitas por aprobar y los paseos hechos, por días o por semanas.
struct ShelterAgendaView: View
{
    @State private var day = Calendar.current.startOfDay(for: .now)
    @State private var showsWeek = false
    @State private var showsMonth = false
    @State private var showsAllPending = false
    
    @Environment(ShelterStore.self) private var store
    @Environment(VisitStore.self) private var visits
    
    private let calendar = Calendar.current
    private let shortCount = 2
    
    private var today: Date { calendar.startOfDay(for: .now) }
    private var shownDays: [Date] { showsWeek ? day.week : [day] }
    
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 22)
            {
                pending
                
                CalendarHeader(
                    day: day,
                    showsMonth: showsMonth,
                    highlightsDay: !showsWeek,
                    isMarked: visits.hasVisits,
                    isDone: { !walks(on: $0).isEmpty },
                    onSelect: { select($0, week: false) },
                    onWeek: { select($0, week: showsWeek) }
                )
                
                shortcuts
                summary
                days
                confirmed
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .refreshable { await load() }
        .detailScreen { MonthToggle(showsMonth: $showsMonth) }
        .task { await load() }
    }
    
    // MARK: - Por aprobar
    @ViewBuilder
    private var pending: some View
    {
        let list = visits.unanswered
        
        if !list.isEmpty
        {
            DetailSection(title: tr("Por aprobar (\(list.count))"))
            {
                VStack(spacing: 12) { ForEach(showsAllPending ? list : Array(list.prefix(shortCount))) { VisitRow(visit: $0, showsDay: true) } }
                
                if list.count > shortCount
                {
                    Button(showsAllPending ? tr("Ver menos") : tr("Ver todas")) { withAnimation(.snappy) { showsAllPending.toggle() } }
                        .font(Fonts.Manrope.bold(15))
                        .foregroundStyle(Colors.green)
                        .underline()
                        .frame(maxWidth: .infinity)
                        .padding(.top, 4)
                }
            }
        }
    }
    
    // MARK: - Días
    private var shortcuts: some View
    {
        ScrollView(.horizontal, showsIndicators: false)
        {
            HStack(spacing: 10)
            {
                shortcut(tr("Hoy"), daysAgo: 0, week: false)
                shortcut(tr("Ayer"), daysAgo: 1, week: false)
                shortcut(tr("Esta semana"), daysAgo: 0, week: true)
                shortcut(tr("Semana pasada"), daysAgo: 7, week: true)
            }
            .padding(.vertical, 2)
        }
        .scrollClipDisabled()
    }
    
    @ViewBuilder
    private func shortcut(_ title: String, daysAgo: Int, week: Bool) -> some View
    {
        if let date = calendar.date(byAdding: .day, value: -daysAgo, to: today)
        {
            let isOn = showsWeek == week && calendar.isDate(date, equalTo: day, toGranularity: week ? .weekOfYear : .day)
            
            Button { select(date, week: week) } label: { SketchChip(title: title, isOn: isOn) }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? .isSelected : [])
        }
    }
    
    private var summary: some View
    {
        let walks = shownDays.flatMap(walks).filter { $0.status == .completed }
        let km = Double(walks.reduce(0) { $0 + $1.distance_m }) / 1000
        
        return HStack(spacing: 0)
        {
            StatValue(value: walks.count.formatted(.number.locale(AppLanguage.shared.locale)), title: tr("Paseos hechos"))
            StatValue(value: km.formatted(.number.precision(.fractionLength(1)).locale(AppLanguage.shared.locale)), title: tr("Kilómetros"))
            StatValue(value: walks.reduce(0) { $0 + $1.duration }.durationText, title: tr("Tiempo"))
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 10)
        .sketchCard(fill: Colors.leaf, seed: 44)
    }
    
    @ViewBuilder
    private var days: some View
    {
        let list = shownDays.filter { !visits.visits(on: $0).isEmpty || !walks(on: $0).isEmpty }
        
        if list.isEmpty
        {
            DoodleMessage(
                image: .leash,
                title: showsWeek ? tr("Nada para esta semana") : tr("Nada para este día"),
                message: day < today ? tr("No hubo visitas ni paseos.") : tr("Aquí verás a quién quiere venir a pasear.")
            )
            .frame(maxWidth: .infinity)
        }
        
        ForEach(list, id: \.self)
        {
            date in
            DetailSection(title: date.dayTitle)
            {
                VStack(spacing: 12)
                {
                    ForEach(visits.visits(on: date)) { VisitRow(visit: $0) }
                    ForEach(walks(on: date)) { ShelterWalkRow(walk: $0) }
                }
            }
        }
    }
    
    /// Las aceptadas que caen fuera de los días que se están viendo.
    @ViewBuilder
    private var confirmed: some View
    {
        let list = visits.upcoming.filter { visit in visit.status == .accepted && !shownDays.contains { calendar.isDate(visit.starts_at, inSameDayAs: $0) } }
        
        if !list.isEmpty
        {
            DetailSection(title: tr("Próximas visitas")) { VStack(spacing: 12) { ForEach(list) { VisitRow(visit: $0, showsDay: true) } } }
        }
    }
    
    // MARK: - Datos
    private func walks(on date: Date) -> [ShelterWalk] { store.walks.filter { calendar.isDate($0.started_at, inSameDayAs: date) } }
    
    private func load() async
    {
        async let calendar: Void = visits.load()
        await store.load()
        await calendar
    }
    
    private func select(_ date: Date, week: Bool)
    {
        withAnimation(.snappy)
        {
            day = calendar.startOfDay(for: date)
            showsWeek = week
        }
    }
}

/// Un número con su nombre debajo.
struct StatValue: View
{
    let value: String
    let title: String
    
    var body: some View
    {
        VStack(spacing: 2)
        {
            Text(value).font(Fonts.hand(22)).foregroundStyle(Colors.darkGreen).contentTransition(.numericText())
            Text(title).font(Fonts.Manrope.medium(12)).foregroundStyle(Colors.green)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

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
    
    private var week: [Date]
    {
        guard let start = calendar.dateInterval(of: .weekOfYear, for: day)?.start else { return [] }
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }
    
    private var canPropose: Bool
    {
        guard !store.isShelter, let last = calendar.date(byAdding: .day, value: VisitRequest.maxDays, to: .now) else { return false }
        return day >= calendar.startOfDay(for: .now) && day <= last
    }
    
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 20)
            {
                header
                
                if showsMonth
                {
                    DatePicker("Día", selection: Binding(get: { day }, set: { select($0) }), displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .labelsHidden()
                        .tint(Colors.darkGreen)
                        .padding(10)
                        .sketchCard(seed: 16)
                }
                else
                {
                    DayStrip(days: week, selection: day, isMarked: store.hasVisits, onSelect: select)
                        .padding(8)
                        .sketchCard(seed: 16)
                }
                
                DetailSection(title: day.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguage.shared.locale)).capitalizedFirst) { schedule }
                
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
        .detailScreen
        {
            Button { withAnimation(.snappy) { showsMonth.toggle() } } label: { CircleIcon(systemName: "calendar", fill: showsMonth ? Colors.leaf : .white) }
                .buttonStyle(.plain)
                .accessibilityLabel(showsMonth ? "Ver la semana" : "Ver el mes")
        }
        .task { await store.load() }
    }
    
    private var header: some View
    {
        HStack(spacing: 4)
        {
            Text(day.formatted(.dateTime.month(.wide).year().locale(AppLanguage.shared.locale)).capitalizedFirst)
                .font(Fonts.hand(28))
                .foregroundStyle(Colors.darkGreen)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            
            Spacer()
            
            if !showsMonth
            {
                arrow("chevron.left", tr("Semana anterior"), days: -7)
                arrow("chevron.right", tr("Semana siguiente"), days: 7)
            }
        }
    }
    
    private func arrow(_ icon: String, _ label: String, days: Int) -> some View
    {
        Button { if let date = calendar.date(byAdding: .day, value: days, to: day) { select(date) } } label:
        {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Colors.darkGreen)
                .frame(width: 44, height: 44)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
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
                message: store.isShelter ? tr("Aquí verás a quién quiere venir a pasear.") : canPropose ? tr("Dile a un refugio que te gustaría ir a pasear.") : tr("Elige otro día para ver o proponer visitas.")
            )
            .frame(maxWidth: .infinity)
        }
    }
    
    private func select(_ date: Date)
    {
        withAnimation(.snappy) { day = calendar.startOfDay(for: date) }
    }
}

private extension String
{
    var capitalizedFirst: String { prefix(1).uppercased() + dropFirst() }
}

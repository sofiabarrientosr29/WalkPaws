import SwiftUI

/// Cuánto, cuándo y con quién pasea un perro del refugio.
struct DogWalkStats: View
{
    enum Period: CaseIterable
    {
        case week, month, halfYear, custom
        
        var title: LocalizedStringResource
        {
            switch self
            {
            case .week: .sevenDays
            case .month: .fourWeeks
            case .halfYear: .sixMonths
            case .custom: .dates
            }
        }
    }
    
    private enum Limit { case from, until }
    
    private enum Moment: CaseIterable
    {
        case morning, afternoon, night
        
        init(_ date: Date)
        {
            self = switch Calendar.current.component(.hour, from: date)
            {
            case 6..<14: .morning
            case 14..<20: .afternoon
            default: .night
            }
        }
        
        var title: LocalizedStringResource
        {
            switch self
            {
            case .morning: .morning
            case .afternoon: .afternoon
            case .night: .night
            }
        }
        
        var icon: ImageResource
        {
            switch self
            {
            case .morning: .icnSunrise
            case .afternoon: .icnSun
            case .night: .icnMoon
            }
        }
    }
    
    private struct Bar: Identifiable
    {
        let id: Date
        let title: String
        let count: Int
    }
    
    let dog: Dog
    
    
    @State private var period = Period.week
    @State private var from = Calendar.current.date(byAdding: .month, value: -1, to: Calendar.current.startOfDay(for: .now)) ?? .now
    @State private var until = Date.now
    /// La fecha que se está cambiando, con el calendario abierto.
    @State private var editing: Limit?
    
    private let calendar = Calendar.current
    
    var body: some View
    {
        let all = ShelterManager.shared.walks(of: dog.id).filter { $0.status == .completed }
        let bars = bars(all)
        let walks = all.filter { $0.startedAt >= bars.first?.id ?? .now && $0.startedAt < end }
        
        DetailSection(title: .statistics)
        {
            HStack(spacing: 0)
            {
                StatValue(value: "\(all.filter { calendar.isDateInToday($0.startedAt) }.count)", title: .today)
                StatValue(value: "\(all.filter { $0.startedAt >= start(daysAgo: 6) }.count)", title: .in7Days)
                StatValue(value: "\(dog.walksCount)", title: .inTotal)
            }
            .padding(.vertical, 12)
            .sketchCard(fill: Colors.leaf, seed: 45)
            
            ChipPicker(options: Period.allCases, title: \.title, selection: $period.animation(.snappy)).padding(.vertical, 6)
            
            if period == .custom { dates(since: all.last?.startedAt ?? .now) }
            
            VStack(alignment: .leading, spacing: 18)
            {
                chart(bars)
                
                if walks.isEmpty { Text(.noWalksInPeriod).style(Styles.detail1) }
                else
                {
                    averages(walks, since: bars.first?.id ?? .now)
                    moments(walks)
                    favourite(walks)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .sketchCard(seed: 46)
        }
    }
    
    // MARK: - Fechas
    /// Se puede elegir desde el primer paseo o, si es más reciente, desde hace seis meses.
    private func dates(since firstWalk: Date) -> some View
    {
        let oldest = min(calendar.startOfDay(for: firstWalk), calendar.date(byAdding: .month, value: -6, to: start(daysAgo: 0)) ?? .now)
        
        return VStack(spacing: 14)
        {
            HStack(spacing: 14)
            {
                FormField(title: .fromTime) { dateButton(.from, .fromTime, from) }
                FormField(title: .toTime) { dateButton(.until, .toTime, until) }
            }
            
            switch editing
            {
            case .from: datePicker(.fromTime, $from, in: oldest...max(oldest, until))
            case .until: datePicker(.toTime, $until, in: from...max(from, .now))
            case nil: EmptyView()
            }
        }
        .padding(.bottom, 6)
    }
    
    private func dateButton(_ limit: Limit, _ title: LocalizedStringResource, _ date: Date) -> some View
    {
        let text = date.formatted(.dateTime.day().month(.abbreviated).year().locale(LanguageManager.shared.locale))
        
        return Button { withAnimation(.snappy) { editing = editing == limit ? nil : limit } } label:
        {
            HStack(spacing: 8)
            {
                Image(.icnCalendar).iconSize(20).foregroundStyle(Colors.orange)
                Text(text).style(Styles.button).lineLimit(1).minimumScaleFactor(0.8)
            }
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .sketchCard(fill: editing == limit ? Colors.softYellow : .white, seed: 24)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityValue(text)
    }
    
    /// El calendario se cierra al elegir el día.
    private func datePicker(_ title: LocalizedStringResource, _ date: Binding<Date>, in range: ClosedRange<Date>) -> some View
    {
        DatePicker(title, selection: date, in: range, displayedComponents: .date)
            .datePickerStyle(.graphical)
            .labelsHidden()
            .tint(Colors.darkGreen)
            .environment(\.locale, LanguageManager.shared.locale)
            .padding(10)
            .sketchCard(seed: 16)
            .onChange(of: date.wrappedValue) { withAnimation(.snappy) { editing = nil } }
    }
    
    /// Hasta cuándo se cuentan los paseos: el último día elegido entra entero.
    private var end: Date
    {
        guard period == .custom else { return .distantFuture }
        return calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: until)) ?? .now
    }
    
    // MARK: - Gráfico
    private func chart(_ bars: [Bar]) -> some View
    {
        let top = max(bars.map(\.count).max() ?? 0, 1), height = 96.0
        
        return HStack(alignment: .bottom, spacing: 8)
        {
            ForEach(bars)
            {
                bar in
                VStack(spacing: 4)
                {
                    Text(bar.count, format: .number).font(Fonts.Manrope.bold(12)).foregroundStyle(Colors.darkGreen).opacity(bar.count > 0 ? 1 : 0)
                    
                    if bar.count > 0
                    {
                        SketchShape(radius: 7, seed: UInt64(bar.title.count + bar.count), wobble: 1)
                            .fill(Colors.orange)
                            .frame(maxWidth: 34)
                            .frame(height: max(14, height * Double(bar.count) / Double(top)))
                    }
                    else { Capsule().fill(Colors.leaf).frame(maxWidth: 34).frame(height: 4) }
                    
                    Text(bar.title).font(Fonts.Manrope.medium(11)).foregroundStyle(Colors.gray).lineLimit(1).minimumScaleFactor(0.7)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement()
                .accessibilityLabel(bar.title)
                .accessibilityValue(bar.count == 1 ? .oneWalk : .walksCount(bar.count))
            }
        }
        .frame(height: height + 40, alignment: .bottom)
    }
    
    /// Cada barra empieza en su fecha y acaba donde empieza la siguiente.
    private func bars(_ walks: [ShelterWalk]) -> [Bar]
    {
        let locale = LanguageManager.shared.locale
        let starts: [Date], style: Date.FormatStyle
        
        switch period
        {
        case .week:
            starts = (0..<7).reversed().map { start(daysAgo: $0) }
            style = .dateTime.weekday(.abbreviated)
        case .month:
            starts = (0..<4).reversed().map { start(daysAgo: $0 * 7 + 6) }
            style = .dateTime.day().month(.abbreviated)
        case .halfYear:
            let month = calendar.dateInterval(of: .month, for: .now)?.start ?? .now
            starts = (0..<6).reversed().compactMap { calendar.date(byAdding: .month, value: -$0, to: month) }
            style = .dateTime.month(.abbreviated)
        case .custom:
            (starts, style) = customStarts()
        }
        
        return starts.enumerated().map
        {
            index, date in
            let end = index + 1 < starts.count ? starts[index + 1] : self.end
            return Bar(id: date, title: date.formatted(style.locale(locale)), count: walks.filter { $0.startedAt >= date && $0.startedAt < end }.count)
        }
    }
    
    /// Barras por días, semanas o meses según lo largo que sea el periodo, para que nunca haya más de siete.
    private func customStarts() -> ([Date], Date.FormatStyle)
    {
        let first = calendar.startOfDay(for: from)
        let days = calendar.dateComponents([.day], from: first, to: end).day ?? 1
        let day = Date.FormatStyle.dateTime.day().month(.abbreviated)
        
        if days <= 7 { return (starts(from: first, every: 1, .day), day) }
        if days <= 49 { return (starts(from: first, every: 7, .day), day) }
        
        // La primera barra empieza el día elegido y las demás, el día 1 de su mes.
        let month = calendar.dateInterval(of: .month, for: first)?.start ?? first
        let count = starts(from: month, every: 1, .month).count
        let months = starts(from: month, every: (count + 6) / 7, .month)
        
        return ([first] + months.dropFirst(), count <= 7 ? .dateTime.month(.abbreviated) : .dateTime.month(.twoDigits).year(.twoDigits))
    }
    
    private func starts(from first: Date, every step: Int, _ unit: Calendar.Component) -> [Date]
    {
        var result = [first]
        while let next = calendar.date(byAdding: unit, value: step * result.count, to: first), next < end { result.append(next) }
        return result
    }
    
    private func start(daysAgo: Int) -> Date
    {
        calendar.date(byAdding: .day, value: -daysAgo, to: calendar.startOfDay(for: .now)) ?? .now
    }
    
    // MARK: - Resumen
    private func averages(_ walks: [ShelterWalk], since start: Date) -> some View
    {
        let count = Double(walks.count), locale = LanguageManager.shared.locale
        let km = Double(walks.reduce(0) { $0 + $1.distance }) / 1000 / count
        let weeks = max(1, min(end, .now).timeIntervalSince(start) / 86400 / 7)
        let busiest = Dictionary(grouping: walks) { calendar.startOfDay(for: $0.startedAt) }.values.map(\.count).max() ?? 0
        
        return VStack(spacing: 14)
        {
            HStack(spacing: 0)
            {
                StatValue(value: (count / weeks).formatted(.number.precision(.fractionLength(0...1)).locale(locale)), title: .perWeek)
                StatValue(value: "\(busiest)", title: .mostInOneDay)
            }
            
            HStack(spacing: 0)
            {
                StatValue(value: km.formatted(.number.precision(.fractionLength(1)).locale(locale)) + " km", title: .perWalk)
                StatValue(value: (walks.reduce(0) { $0 + $1.duration } / count).durationText, title: .timePerWalk)
            }
        }
    }
    
    private func moments(_ walks: [ShelterWalk]) -> some View
    {
        let counts = Dictionary(grouping: walks) { Moment($0.startedAt) }.mapValues(\.count)
        let top = counts.values.max() ?? 0
        let favourites = counts.filter { $0.value == top }.keys
        
        let headline: LocalizedStringResource = switch favourites.count == 1 ? favourites.first : nil
        {
        case .morning: .walksMoreMornings
        case .afternoon: .walksMoreAfternoons
        case .night: .walksMoreAtNight
        case nil: .walksAtDifferentTimes
        }
        
        return VStack(alignment: .leading, spacing: 10)
        {
            Text(headline).style(Styles.cellTitle)
            
            ForEach(Moment.allCases, id: \.self)
            {
                moment in
                let count = counts[moment] ?? 0
                
                HStack(spacing: 10)
                {
                    Image(moment.icon).iconSize(18).foregroundStyle(Colors.orange).frame(width: 20).accessibilityHidden(true)
                    Text(moment.title).style(Styles.text3).lineLimit(1).minimumScaleFactor(0.7).frame(width: 74, alignment: .leading)
                    SketchProgress(value: Double(count) / Double(walks.count), color: Colors.yellow, height: 16)
                    Text(count, format: .number).style(Styles.message).frame(width: 26, alignment: .trailing)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
    
    @ViewBuilder
    private func favourite(_ walks: [ShelterWalk]) -> some View
    {
        let counts = Dictionary(grouping: walks, by: \.userId).mapValues(\.count)
        
        if let best = counts.max(by: { ($0.value, $1.key.uuidString) < ($1.value, $0.key.uuidString) }), best.value > 1, let walker = ShelterManager.shared.people[best.key]
        {
            HStack(spacing: 12)
            {
                UserAvatar(name: walker.name, url: walker.avatarPath.flatMap { ShelterManager.shared.avatarURLs[$0] }, size: 40)
                
                VStack(alignment: .leading, spacing: 1)
                {
                    Text(.favoriteCompany).font(Fonts.Manrope.medium(12)).foregroundStyle(Colors.gray)
                    Text(.nameAndWalks(walker.name, best.value)).style(Styles.button)
                }
            }
            .accessibilityElement(children: .combine)
        }
    }
}

import SwiftUI

/// Cuánto, cuándo y con quién pasea un perro del refugio.
struct DogWalkStats: View
{
    enum Period: CaseIterable
    {
        case week, month, halfYear
        
        var title: String
        {
            switch self
            {
            case .week: tr("7 días")
            case .month: tr("4 semanas")
            case .halfYear: tr("6 meses")
            }
        }
    }
    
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
        
        var title: String
        {
            switch self
            {
            case .morning: tr("Mañana")
            case .afternoon: tr("Tarde")
            case .night: tr("Noche")
            }
        }
        
        var icon: String
        {
            switch self
            {
            case .morning: "sunrise.fill"
            case .afternoon: "sun.max.fill"
            case .night: "moon.stars.fill"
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
    
    @Environment(ShelterStore.self) private var store
    
    @State private var period = Period.week
    
    private let calendar = Calendar.current
    
    var body: some View
    {
        let all = store.walks(of: dog.id).filter { $0.status == .completed }
        let bars = bars(all)
        let walks = all.filter { $0.started_at >= bars.first?.id ?? .now }
        
        DetailSection(title: tr("Estadísticas"))
        {
            HStack(spacing: 0)
            {
                StatValue(value: "\(all.filter { calendar.isDateInToday($0.started_at) }.count)", title: tr("Hoy"))
                StatValue(value: "\(all.filter { $0.started_at >= start(daysAgo: 6) }.count)", title: tr("En 7 días"))
                StatValue(value: "\(dog.walks_count)", title: tr("En total"))
            }
            .padding(.vertical, 12)
            .sketchCard(fill: Colors.leaf, seed: 45)
            
            ChipPicker(options: Period.allCases, title: \.title, selection: $period.animation(.snappy)).padding(.vertical, 6)
            
            VStack(alignment: .leading, spacing: 18)
            {
                chart(bars)
                
                if walks.isEmpty { Text("No ha paseado en este tiempo.").font(Fonts.Manrope.medium(15)).foregroundStyle(Colors.gray) }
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
                .accessibilityValue(bar.count == 1 ? tr("1 paseo") : tr("\(bar.count) paseos"))
            }
        }
        .frame(height: height + 40, alignment: .bottom)
    }
    
    /// Cada barra empieza en su fecha y acaba donde empieza la siguiente.
    private func bars(_ walks: [ShelterWalk]) -> [Bar]
    {
        let locale = AppLanguage.shared.locale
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
        }
        
        return starts.enumerated().map
        {
            index, date in
            let end = index + 1 < starts.count ? starts[index + 1] : .distantFuture
            return Bar(id: date, title: date.formatted(style.locale(locale)), count: walks.filter { $0.started_at >= date && $0.started_at < end }.count)
        }
    }
    
    private func start(daysAgo: Int) -> Date
    {
        calendar.date(byAdding: .day, value: -daysAgo, to: calendar.startOfDay(for: .now)) ?? .now
    }
    
    // MARK: - Resumen
    private func averages(_ walks: [ShelterWalk], since start: Date) -> some View
    {
        let count = Double(walks.count), locale = AppLanguage.shared.locale
        let km = Double(walks.reduce(0) { $0 + $1.distance_m }) / 1000 / count
        let weeks = max(1, Date.now.timeIntervalSince(start) / 86400 / 7)
        let busiest = Dictionary(grouping: walks) { calendar.startOfDay(for: $0.started_at) }.values.map(\.count).max() ?? 0
        
        return VStack(spacing: 14)
        {
            HStack(spacing: 0)
            {
                StatValue(value: (count / weeks).formatted(.number.precision(.fractionLength(0...1)).locale(locale)), title: tr("Por semana"))
                StatValue(value: "\(busiest)", title: tr("Máximo en un día"))
            }
            
            HStack(spacing: 0)
            {
                StatValue(value: km.formatted(.number.precision(.fractionLength(1)).locale(locale)) + " km", title: tr("Por paseo"))
                StatValue(value: (walks.reduce(0) { $0 + $1.duration } / count).durationText, title: tr("Tiempo por paseo"))
            }
        }
    }
    
    private func moments(_ walks: [ShelterWalk]) -> some View
    {
        let counts = Dictionary(grouping: walks) { Moment($0.started_at) }.mapValues(\.count)
        let top = counts.values.max() ?? 0
        let favourites = counts.filter { $0.value == top }.keys
        
        let headline = switch favourites.count == 1 ? favourites.first : nil
        {
        case .morning: tr("Pasea más por la mañana")
        case .afternoon: tr("Pasea más por la tarde")
        case .night: tr("Pasea más por la noche")
        case nil: tr("Pasea a distintas horas")
        }
        
        return VStack(alignment: .leading, spacing: 10)
        {
            Text(headline).font(Fonts.hand(18)).foregroundStyle(Colors.darkGreen)
            
            ForEach(Moment.allCases, id: \.self)
            {
                moment in
                let count = counts[moment] ?? 0
                
                HStack(spacing: 10)
                {
                    Image(systemName: moment.icon).font(.system(size: 14)).foregroundStyle(Colors.orange).frame(width: 20).accessibilityHidden(true)
                    Text(moment.title).font(Fonts.Manrope.medium(14)).foregroundStyle(Colors.green).lineLimit(1).minimumScaleFactor(0.7).frame(width: 74, alignment: .leading)
                    SketchProgress(value: Double(count) / Double(walks.count), color: Colors.yellow, height: 16)
                    Text(count, format: .number).font(Fonts.Manrope.bold(14)).foregroundStyle(Colors.darkGreen).frame(width: 26, alignment: .trailing)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
    
    @ViewBuilder
    private func favourite(_ walks: [ShelterWalk]) -> some View
    {
        let counts = Dictionary(grouping: walks, by: \.user_id).mapValues(\.count)
        
        if let best = counts.max(by: { ($0.value, $1.key.uuidString) < ($1.value, $0.key.uuidString) }), best.value > 1, let walker = store.walkers[best.key]
        {
            HStack(spacing: 12)
            {
                UserAvatar(name: walker.name, url: walker.avatar_path.flatMap { store.avatarURLs[$0] }, size: 40)
                
                VStack(alignment: .leading, spacing: 1)
                {
                    Text("Su compañía favorita").font(Fonts.Manrope.medium(12)).foregroundStyle(Colors.gray)
                    Text("\(walker.name) · \(best.value) paseos").font(Fonts.Manrope.bold(15)).foregroundStyle(Colors.darkGreen)
                }
            }
            .accessibilityElement(children: .combine)
        }
    }
}

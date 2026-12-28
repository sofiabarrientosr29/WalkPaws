import SwiftUI

/// Mes, flechas y los días de la semana. También puede enseñar el mes entero.
struct CalendarHeader: View
{
    let day: Date
    let showsMonth: Bool
    /// Sin un día marcado cuando se mira la semana entera.
    var highlightsDay = true
    let isMarked: (Date) -> Bool
    var isDone: (Date) -> Bool = { _ in false }
    let onSelect: (Date) -> Void
    /// Al pasar de semana. Si no se indica, elige el mismo día de la otra semana.
    var onWeek: ((Date) -> Void)?
    
    private let calendar = Calendar.current
    
    var body: some View
    {
        VStack(alignment: .leading, spacing: 20)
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
            
            Group
            {
                if showsMonth
                {
                    DatePicker("Día", selection: Binding(get: { day }, set: onSelect), displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .labelsHidden()
                        .tint(Colors.darkGreen)
                        .padding(10)
                }
                else
                {
                    DayStrip(days: day.week, selection: highlightsDay ? day : nil, isMarked: isMarked, isDone: isDone, onSelect: onSelect).padding(8)
                }
            }
            .sketchCard(seed: 16)
        }
    }
    
    private func arrow(_ icon: String, _ label: String, days: Int) -> some View
    {
        Button { if let date = calendar.date(byAdding: .day, value: days, to: day) { (onWeek ?? onSelect)(date) } } label:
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
}

/// Botón de arriba para cambiar entre la semana y el mes.
struct MonthToggle: View
{
    @Binding var showsMonth: Bool
    
    var body: some View
    {
        Button { withAnimation(.snappy) { showsMonth.toggle() } } label: { CircleIcon(systemName: "calendar", fill: showsMonth ? Colors.leaf : .white) }
            .buttonStyle(.plain)
            .accessibilityLabel(showsMonth ? "Ver la semana" : "Ver el mes")
    }
}

extension Date
{
    /// Los siete días de su semana.
    var week: [Date]
    {
        let calendar = Calendar.current
        guard let start = calendar.dateInterval(of: .weekOfYear, for: self)?.start else { return [] }
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }
    
    /// "Lunes, 28 de diciembre"
    var dayTitle: String { formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguage.shared.locale)).capitalizedFirst }
}

extension String
{
    var capitalizedFirst: String { prefix(1).uppercased() + dropFirst() }
}

import SwiftUI

/// Mes, flechas y los días de la semana. Al tocarlo se agranda y enseña el mes entero; al elegir un día vuelve a la semana.
struct CalendarHeader: View
{
  let day: Date
  @Binding var showsMonth: Bool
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
        Button(action: toggle) { title }
          .buttonStyle(.plain)
          .accessibilityAddTraits(.isHeader)
          .accessibilityHint(showsMonth ? .showWeek : .showMonth)
        
        Spacer()
        
        if !showsMonth
        {
          arrow(.icnChevronLeft, .previousWeek, days: -7)
          arrow(.icnChevronRight, .nextWeek, days: 7)
        }
      }
      
      Group
      {
        if showsMonth
        {
          DatePicker(.day, selection: Binding(get: { day }, set: pick), displayedComponents: .date)
            .datePickerStyle(.graphical)
            .labelsHidden()
            .tint(Colors.darkGreen)
            .padding(10)
        }
        else
        {
          DayStrip(days: day.week, selection: highlightsDay ? day : nil, isMarked: isMarked, isDone: isDone, onSelect: tap)
            .padding(8)
            .contentShape(.rect)
            .onTapGesture(perform: toggle)
        }
      }
      .sketchCard(seed: 16)
    }
  }
  
  private var title: some View
  {
    HStack(spacing: 6)
    {
      Text(day.formatted(.dateTime.month(.wide).year().locale(LanguageManager.shared.locale)).capitalizedFirst)
        .style(Styles.title3)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
      
      Image(.icnChevronDown)
        .iconSize(20)
        .foregroundStyle(Colors.orange)
        .rotationEffect(.degrees(showsMonth ? 180 : 0))
        .accessibilityHidden(true)
    }
    .contentShape(.rect)
  }
  
  private func toggle()
  {
    withAnimation(.snappy) { showsMonth.toggle() }
  }
  
  /// Un día distinto se elige; el que ya está elegido abre el mes.
  private func tap(_ date: Date)
  {
    if highlightsDay, calendar.isDate(date, inSameDayAs: day) { toggle() }
    else { onSelect(date) }
  }
  
  private func pick(_ date: Date)
  {
    onSelect(date)
    toggle()
  }
  
  private func arrow(_ icon: ImageResource, _ label: LocalizedStringResource, days: Int) -> some View
  {
    Button { if let date = calendar.date(byAdding: .day, value: days, to: day) { (onWeek ?? onSelect)(date) } } label:
    {
      Image(icon)
        .iconSize(22)
        .foregroundStyle(Colors.darkGreen)
        .frame(width: 44, height: 44)
        .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .accessibilityLabel(label)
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
  var dayTitle: String { formatted(.dateTime.weekday(.wide).day().month(.wide).locale(LanguageManager.shared.locale)).capitalizedFirst }
}

extension String
{
  var capitalizedFirst: String { prefix(1).uppercased() + dropFirst() }
}


// MARK: - Preview
#Preview
{
  @Previewable @State var showsMonth = false
  PreviewBox { CalendarHeader(day: .now, showsMonth: $showsMonth, isMarked: { _ in true }, onSelect: { _ in }) }
}

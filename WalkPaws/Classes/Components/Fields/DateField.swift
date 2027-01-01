import SwiftUI

/// Fecha escrita a la izquierda, como los demás campos. Al tocarla se abre el calendario debajo.
struct DateField: View
{
  let title: LocalizedStringResource
  @Binding var date: Date
  let range: ClosedRange<Date>
  /// Ruedas en vez de calendario, mejor para fechas de hace años.
  var usesWheels = false
  var timeZone = TimeZone.current
  
  @State private var isOpen = false
  
  private var text: String
  {
    date.formatted(Date.FormatStyle(locale: LanguageManager.shared.locale, timeZone: timeZone).day().month(.wide).year())
  }
  
  var body: some View
  {
    VStack(spacing: 10)
    {
      Button { withAnimation(.snappy) { isOpen.toggle() } } label:
      {
        HStack(spacing: 10)
        {
          Image(.icnCalendar).iconSize(22).foregroundStyle(Colors.orange).frame(width: 22)
          Text(text).style(Styles.value).lineLimit(1)
          Spacer(minLength: 0)
          Image(.icnChevronDown).iconSize(17).foregroundStyle(Colors.darkGreen).rotationEffect(.degrees(isOpen ? 180 : 0))
        }
        .padding(.horizontal, 16)
        .frame(height: 54)
        .sketchCard(fill: isOpen ? Colors.softYellow : .white, seed: 24)
        .contentShape(.rect)
      }
      .buttonStyle(.plain)
      .accessibilityLabel(title)
      .accessibilityValue(text)
      
      if isOpen { picker }
    }
  }
  
  private var picker: some View
  {
    Group
    {
      if usesWheels { datePicker.datePickerStyle(.wheel) }
      else { datePicker.datePickerStyle(.graphical).onChange(of: date) { withAnimation(.snappy) { isOpen = false } } }
    }
    .labelsHidden()
    .tint(Colors.darkGreen)
    .environment(\.locale, LanguageManager.shared.locale)
    .environment(\.timeZone, timeZone)
    .padding(10)
    .frame(maxWidth: .infinity)
    .sketchCard(seed: 16)
  }
  
  private var datePicker: some View
  {
    DatePicker(title, selection: $date, in: range, displayedComponents: .date)
  }
}


// MARK: - Preview
#Preview { PreviewBox { DateField(title: .day, date: .constant(.now), range: .now...PreviewData.daysAgo(-60)) } }

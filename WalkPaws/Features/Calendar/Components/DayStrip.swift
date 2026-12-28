import SwiftUI

/// Siete días seguidos. Un punto naranja marca los que tienen visita y uno verde, los que tienen paseos hechos.
struct DayStrip: View
{
    let days: [Date]
    let selection: Date?
    let isMarked: (Date) -> Bool
    var isDone: (Date) -> Bool = { _ in false }
    let onSelect: (Date) -> Void
    
    var body: some View
    {
        HStack(spacing: 0) { ForEach(days, id: \.self) { day($0) } }
    }
    
    private func day(_ date: Date) -> some View
    {
        let calendar = Calendar.current, locale = AppLanguage.shared.locale
        let isSelected = selection.map { calendar.isDate(date, inSameDayAs: $0) } ?? false
        let isMarked = isMarked(date), isDone = isDone(date)
        let isPast = date < calendar.startOfDay(for: .now)
        let color = isSelected ? Colors.beis : isPast ? Colors.lightGreyGreen : Colors.darkGreen
        
        return Button { onSelect(date) } label:
        {
            VStack(spacing: 3)
            {
                Text(date.formatted(.dateTime.weekday(.abbreviated).locale(locale)).replacing(".", with: "").uppercased(with: locale))
                    .font(Fonts.Manrope.medium(11))
                
                Text(date, format: .dateTime.day()).font(Fonts.hand(19))
                
                HStack(spacing: 3)
                {
                    if isMarked { Circle().fill(Colors.orange).frame(width: 6, height: 6) }
                    if isDone { Circle().fill(Colors.lightGreenFooter).frame(width: 6, height: 6) }
                }
                .frame(height: 6)
            }
            .foregroundStyle(color)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(maxWidth: 44)
            .frame(height: 64)
            .background { if isSelected { SketchShape(radius: 18, seed: 9).fill(Colors.darkGreen) } }
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(date.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(locale)))
        .accessibilityValue([isMarked ? tr("Con visita") : nil, isDone ? tr("Con paseos") : nil].compactMap(\.self).joined(separator: ", "))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

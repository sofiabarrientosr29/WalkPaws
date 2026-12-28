import SwiftUI

/// Siete días seguidos. Un punto marca los que tienen visita.
struct DayStrip: View
{
    let days: [Date]
    let selection: Date
    let isMarked: (Date) -> Bool
    let onSelect: (Date) -> Void
    
    var body: some View
    {
        HStack(spacing: 0) { ForEach(days, id: \.self) { day($0) } }
    }
    
    private func day(_ date: Date) -> some View
    {
        let calendar = Calendar.current, locale = AppLanguage.shared.locale
        let isSelected = calendar.isDate(date, inSameDayAs: selection)
        let isPast = date < calendar.startOfDay(for: .now)
        let color = isSelected ? Colors.beis : isPast ? Colors.lightGreyGreen : Colors.darkGreen
        
        return Button { onSelect(date) } label:
        {
            VStack(spacing: 3)
            {
                Text(date.formatted(.dateTime.weekday(.abbreviated).locale(locale)).replacing(".", with: "").uppercased(with: locale))
                    .font(Fonts.Manrope.medium(11))
                
                Text(date, format: .dateTime.day()).font(Fonts.hand(19))
                
                Circle().fill(isMarked(date) ? Colors.orange : .clear).frame(width: 6, height: 6)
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
        .accessibilityValue(isMarked(date) ? tr("Con visita") : "")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

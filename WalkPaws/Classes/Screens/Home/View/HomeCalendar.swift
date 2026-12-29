import Combine
import SwiftUI

/// Los próximos siete días en Inicio, con lo que hay planeado.
struct HomeCalendar: View
{
    let onDay: (Date) -> Void
    let onVisit: (Visit) -> Void
    
    
    @State private var today = Calendar.current.startOfDay(for: .now)
    
    private var days: [Date] { (0..<7).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: today) } }
    
    var body: some View
    {
        VStack(alignment: .leading, spacing: 12)
        {
            Button { onDay(today) } label:
            {
                HStack
                {
                    Text(.yourCalendar).font(Fonts.hand(22)).accessibilityAddTraits(.isHeader)
                    Spacer()
                    Image(systemName: "arrow.right").font(.system(size: 15, weight: .bold))
                }
                .foregroundStyle(Colors.darkGreen)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            
            DayStrip(days: days, selection: today, isMarked: VisitManager.shared.hasVisits, onSelect: onDay)
            
            if VisitManager.shared.upcoming.isEmpty { example }
            else { ForEach(VisitManager.shared.upcoming.prefix(2)) { VisitRow(visit: $0, showsDay: true, onOpen: onVisit) } }
        }
        .padding(16)
        .sketchCard(seed: 18)
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main))
        {
            _ in
            today = Calendar.current.startOfDay(for: .now)
        }
    }
    
    /// Sin visitas, enseña para qué sirve.
    private var example: some View
    {
        Button { onDay(today) } label:
        {
            HStack(spacing: 12)
            {
                Image(systemName: "calendar.badge.plus").font(.system(size: 22, weight: .semibold)).foregroundStyle(Colors.orange)
                
                VStack(alignment: .leading, spacing: 1)
                {
                    Text(.whichDayToWalk).style(Styles.cellTitleSmall)
                    Text(.pickDayAndTime).style(Styles.text4)
                }
                .multilineTextAlignment(.leading)
                
                Spacer(minLength: 0)
            }
            .padding(12)
            .sketchCard(fill: Colors.softYellow, lineWidth: 1.4, seed: 27, offset: 0)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

import Combine
import SwiftUI

/// Los próximos siete días en Inicio, con lo que hay planeado.
struct HomeCalendar: View
{
    @Environment(VisitStore.self) private var store
    @Environment(Router.self) private var router
    
    @State private var today = Calendar.current.startOfDay(for: .now)
    
    private var days: [Date] { (0..<7).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: today) } }
    
    var body: some View
    {
        VStack(alignment: .leading, spacing: 12)
        {
            Button { open(today) } label:
            {
                HStack
                {
                    Text("Tu calendario").font(Fonts.hand(22)).accessibilityAddTraits(.isHeader)
                    Spacer()
                    Image(systemName: "arrow.right").font(.system(size: 15, weight: .bold))
                }
                .foregroundStyle(Colors.darkGreen)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            
            DayStrip(days: days, selection: today, isMarked: store.hasVisits, onSelect: open)
            
            if store.upcoming.isEmpty { example }
            else { ForEach(store.upcoming.prefix(2)) { VisitRow(visit: $0, showsDay: true) } }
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
        Button { open(today) } label:
        {
            HStack(spacing: 12)
            {
                Image(systemName: "calendar.badge.plus").font(.system(size: 22, weight: .semibold)).foregroundStyle(Colors.orange)
                
                VStack(alignment: .leading, spacing: 1)
                {
                    Text("¿Qué día te apetece pasear?").font(Fonts.hand(17)).foregroundStyle(Colors.darkGreen)
                    Text("Elige día y hora, y el refugio te confirma.").font(Fonts.Manrope.medium(13)).foregroundStyle(Colors.green)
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
    
    private func open(_ day: Date)
    {
        router.open { CalendarView(day: day) }
    }
}

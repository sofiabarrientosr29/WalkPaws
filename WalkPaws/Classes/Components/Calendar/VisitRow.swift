import SwiftUI

/// Una visita en el horario: la hora a la izquierda y con quién a la derecha.
struct VisitRow: View
{
    let visit: Visit
    /// En las listas de varios días también hace falta la fecha, en lugar de la columna de la hora.
    var showsDay = false
    let onOpen: (Visit) -> Void
    
    
    private var isOff: Bool { !visit.isOpen }
    
    var body: some View
    {
        Button { onOpen(visit) } label:
        {
            HStack(alignment: .top, spacing: 10)
            {
                if !showsDay
                {
                    Text(visit.startsAt.hourText)
                        .style(Styles.detail3)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(width: 46, alignment: .leading)
                        .padding(.top, 14)
                }
                
                HStack(spacing: 10)
                {
                    portrait
                    
                    VStack(alignment: .leading, spacing: 1)
                    {
                        Text(title).style(Styles.cellTitleSmall).lineLimit(2)
                        
                        Text(showsDay ? visit.shortText : visit.hoursText)
                            .style(Styles.text4)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .multilineTextAlignment(.leading)
                    
                    Spacer(minLength: 0)
                    VisitBadge(visit: visit)
                }
                .padding(12)
                .sketchCard(fill: fill, seed: UInt64(title.count + 25))
            }
            .opacity(isOff ? 0.65 : 1)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
    
    private var visitor: PublicProfile? { VisitManager.shared.visitors[visit.userId] }
    
    private var title: String
    {
        VisitManager.shared.isShelter ? visitor?.name ?? tr(.walker) : visit.shelter?.name ?? tr(.shelter)
    }
    
    private var fill: Color
    {
        switch visit.status
        {
        case .accepted: Colors.leaf
        case .pending: isOff ? .white : Colors.softYellow
        case .rejected, .cancelled: .white
        }
    }
    
    @ViewBuilder
    private var portrait: some View
    {
        if let dog = visit.dog { DogPortrait(dog: dog, size: 40) }
        else if VisitManager.shared.isShelter { UserAvatar(name: title, url: visitor?.avatarPath.flatMap { VisitManager.shared.avatarURLs[$0] }, size: 40) }
        else { Image(systemName: "pawprint.fill").font(.system(size: 18)).foregroundStyle(Colors.orange).frame(width: 32) }
    }
}

struct VisitBadge: View
{
    let visit: Visit
    
    var body: some View
    {
        Text(visit.statusText)
            .font(Fonts.Manrope.bold(12))
            .foregroundStyle(Colors.darkGreen)
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, 10)
            .frame(height: 26)
            .background(.white.opacity(0.75), in: .capsule)
    }
}

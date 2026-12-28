import SwiftUI

/// Panel del refugio: avisos, perros que necesitan salir y accesos rápidos.
struct ShelterHomeView: View
{
    let onDogs: () -> Void
    let onWalks: () -> Void
    
    @Environment(ShelterStore.self) private var store
    @Environment(Router.self) private var router
    @Environment(VisitStore.self) private var visits
    
    var body: some View
    {
        VStack(alignment: .leading, spacing: 22)
        {
            VStack(alignment: .leading, spacing: 0)
            {
                Text("¡Hola!").font(Fonts.Manrope.medium(16)).foregroundStyle(Colors.green)
                Text(store.shelter?.name ?? "").font(Fonts.hand(28)).foregroundStyle(Colors.darkGreen).accessibilityAddTraits(.isHeader)
            }
            
            notices
            
            HStack(spacing: 12)
            {
                stat(store.dogs.count, tr("Perros"), fill: Colors.leaf, action: onDogs)
                stat(store.walks.filter(\.isOngoing).count, tr("De paseo"), fill: Colors.softYellow, action: onWalks)
                stat(store.walksThisWeek, tr("Paseos en 7 días"), fill: Colors.softOrange, action: onWalks)
            }
            
            HStack(spacing: 12)
            {
                shortcut(tr("Añadir perro"), icon: "plus") { router.open { DogEditorView(dog: nil) } }
                shortcut(tr("Publicar"), icon: "camera.fill") { router.open { CreatePostView() } }
            }
            
            shortcut(tr("Calendario de visitas"), icon: "calendar") { router.open { CalendarView() } }
            shortcut(tr("Donaciones y facturas"), icon: "gift.fill") { router.open { ShelterDonationsView() } }
            
            DetailSection(title: tr("Necesitan salir"))
            {
                if store.dogs.isEmpty
                {
                    DoodleMessage(image: .dogSit, title: tr("Añade a tu primer perro"), message: tr("Los paseadores podrán conocerlo y sacarlo a pasear."))
                }
                else if store.waitingDogs.isEmpty
                {
                    Text("¡Todos han paseado! Aquí te avisaremos cuando a alguno le toque salir.")
                        .font(Fonts.Manrope.medium(15))
                        .foregroundStyle(Colors.green)
                }
                
                ForEach(store.waitingDogs)
                {
                    dog in
                    Button { router.open { ManagedDogView(dogId: dog.id) } } label: { ManagedDogRow(dog: dog) }
                        .buttonStyle(.plain)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    @ViewBuilder
    private var notices: some View
    {
        let open = { router.open { ShelterDonationsView() } }
        
        ForEach(visits.unanswered.prefix(3))
        {
            visit in
            notice(
                tr("\(visits.visitors[visit.user_id]?.name ?? tr("Paseador")) quiere venir a pasear"),
                visit.shortText,
                icon: "calendar.badge.clock",
                fill: Colors.softYellow,
                action: { router.open { VisitDetailView(visit: visit) } }
            )
        }
        
        ForEach(store.pendingInvoices)
        {
            payout in
            let date = payout.invoice_due_at.formatted(.dateTime.day().month(.wide).locale(AppLanguage.shared.locale))
            
            notice(
                payout.isOverdue ? tr("Factura atrasada") : tr("Factura pendiente"),
                payout.isOverdue ? tr("\(payout.title): tenías hasta el \(date). Tus donaciones están en pausa.") : tr("\(payout.title): entrégala antes del \(date)."),
                icon: payout.isOverdue ? "exclamationmark.triangle.fill" : "doc.text.fill",
                fill: payout.isOverdue ? Colors.softOrange : Colors.softYellow,
                action: open
            )
        }
        
        ForEach(store.collectableDogs)
        {
            dog in
            notice(tr("¡\(dog.name) ha llegado al 100 %!"), tr("Ya puedes cobrar su operación."), icon: "party.popper.fill", fill: Colors.leaf, action: open)
        }
    }
    
    private func notice(_ title: String, _ detail: String, icon: String, fill: Color, action: @escaping () -> Void) -> some View
    {
        Button(action: action)
        {
            HStack(spacing: 12)
            {
                Image(systemName: icon).font(.system(size: 22, weight: .semibold)).foregroundStyle(Colors.orange).frame(width: 30)
                
                VStack(alignment: .leading, spacing: 1)
                {
                    Text(title).font(Fonts.hand(18)).foregroundStyle(Colors.darkGreen)
                    Text(detail).font(Fonts.Manrope.medium(14)).foregroundStyle(Colors.green)
                }
                .multilineTextAlignment(.leading)
                
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.system(size: 14, weight: .bold)).foregroundStyle(Colors.darkGreen)
            }
            .padding(14)
            .sketchCard(fill: fill, seed: UInt64(title.count + 8))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
    
    private func stat(_ value: Int, _ title: String, fill: Color, action: @escaping () -> Void) -> some View
    {
        Button(action: action)
        {
            VStack(spacing: 2)
            {
                Text(value, format: .number).font(Fonts.hand(26)).foregroundStyle(Colors.darkGreen).contentTransition(.numericText())
                Text(title).font(Fonts.Manrope.medium(12)).foregroundStyle(Colors.green).multilineTextAlignment(.center).lineLimit(2, reservesSpace: true)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .sketchCard(fill: fill, seed: UInt64(title.count + 60))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
    
    private func shortcut(_ title: String, icon: String, action: @escaping () -> Void) -> some View
    {
        Button(action: action)
        {
            Label(title, systemImage: icon)
                .font(Fonts.Manrope.bold(15))
                .foregroundStyle(Colors.darkGreen)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .sketchCard(seed: UInt64(title.count + 5))
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

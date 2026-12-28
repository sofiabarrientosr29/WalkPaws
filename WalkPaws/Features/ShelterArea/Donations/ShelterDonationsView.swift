import SwiftUI

/// Recaudaciones, cobros ficticios y facturas.
struct ShelterDonationsView: View
{
    @Environment(ShelterStore.self) private var store
    @Environment(Router.self) private var router
    
    @State private var collecting: UUID?
    @State private var alert: AppAlert?
    
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 22)
            {
                Text("Donaciones").font(Fonts.hand(28)).foregroundStyle(Colors.darkGreen).accessibilityAddTraits(.isHeader)
                
                Text("Es una simulación: 1 punto cuenta como 1 € y no se mueve dinero real.")
                    .font(Fonts.Manrope.medium(14))
                    .foregroundStyle(Colors.gray)
                
                if store.payouts.isEmpty, store.donations.isEmpty, store.raisingDogs.isEmpty, store.collectableDogs.isEmpty
                {
                    DoodleMessage(image: .dogSit, title: tr("Aún no hay donaciones"), message: tr("Añade una operación en la ficha de un perro para empezar a recaudar."))
                        .frame(maxWidth: .infinity)
                }
                
                if !store.collectableDogs.isEmpty { DetailSection(title: tr("Listas para cobrar")) { ForEach(store.collectableDogs) { collectable($0) } } }
                if !store.pendingInvoices.isEmpty { DetailSection(title: tr("Facturas por entregar")) { ForEach(store.pendingInvoices) { invoice($0) } } }
                
                if !store.raisingDogs.isEmpty
                {
                    DetailSection(title: tr("Recaudando"))
                    {
                        ForEach(store.raisingDogs)
                        {
                            dog in
                            OperationCard(title: "\(dog.name) · \(dog.operation_title ?? "")", raised: dog.operation_raised, cost: dog.operation_cost ?? 1, isForShelter: true)
                        }
                    }
                }
                
                let done = store.payouts.filter { !$0.isPending }
                if !done.isEmpty { DetailSection(title: tr("Cobradas y justificadas")) { ForEach(done) { row($0.dog_id, $0.title, $0.amount.euros, date: $0.collected_at) } } }
                
                if !store.donations.isEmpty
                {
                    DetailSection(title: tr("Últimas donaciones"))
                    {
                        LazyVStack(spacing: 10)
                        {
                            ForEach(store.donations.prefix(30)) { row($0.dog_id, nil, $0.points == 1 ? tr("1 punto") : tr("\($0.points) puntos"), date: $0.created_at) }
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .refreshable { await store.load() }
        .detailScreen()
        .appAlert($alert)
    }
    
    private func collectable(_ dog: Dog) -> some View
    {
        VStack(spacing: 12)
        {
            OperationCard(title: "\(dog.name) · \(dog.operation_title ?? "")", raised: dog.operation_raised, cost: dog.operation_cost ?? 1, isForShelter: true)
            PrimaryButton(title: tr("Cobrar \(dog.operation_raised.euros)"), isLoading: collecting == dog.id) { confirmCollect(dog) }
        }
    }
    
    private func invoice(_ payout: OperationPayout) -> some View
    {
        VStack(alignment: .leading, spacing: 10)
        {
            HStack(alignment: .firstTextBaseline)
            {
                Text(verbatim: "\(store.dog(payout.dog_id)?.name ?? "") · \(payout.title)").font(Fonts.hand(18)).foregroundStyle(Colors.darkGreen)
                Spacer(minLength: 8)
                Text(payout.amount.euros).font(Fonts.hand(20)).foregroundStyle(Colors.darkGreen)
            }
            
            let date = payout.invoice_due_at.formatted(.dateTime.day().month(.wide).locale(AppLanguage.shared.locale))
            Label(payout.isOverdue ? "Atrasada: tenías hasta el \(date). Tus donaciones están en pausa." : "Tienes hasta el \(date)", systemImage: payout.isOverdue ? "exclamationmark.triangle.fill" : "clock")
                .font(Fonts.Manrope.bold(14))
                .foregroundStyle(payout.isOverdue ? Colors.orange : Colors.green)
            
            if let note = store.invoiceNotes[payout.id]
            {
                Text("Hay que volver a subirla: \(note)").font(Fonts.Manrope.medium(14)).foregroundStyle(Colors.darkGreen)
            }
            
            PrimaryButton(title: tr("Subir factura")) { router.open { InvoiceView(payout: payout) } }
        }
        .padding(16)
        .sketchCard(fill: payout.isOverdue ? Colors.softOrange : Colors.softYellow, seed: 25)
    }
    
    private func row(_ dogId: UUID, _ detail: String?, _ amount: String, date: Date) -> some View
    {
        HStack(spacing: 12)
        {
            let dog = store.dog(dogId)
            if let dog { DogPortrait(dog: dog, size: 44) }
            
            VStack(alignment: .leading, spacing: 0)
            {
                Text(dog?.name ?? tr("Perro")).font(Fonts.hand(17)).foregroundStyle(Colors.darkGreen)
                if let detail { Text(detail).font(Fonts.Manrope.medium(13)).foregroundStyle(Colors.green) }
                Text(date, format: .dateTime.day().month(.wide)).font(Fonts.Manrope.regular(12)).foregroundStyle(Colors.gray)
            }
            .lineLimit(1)
            
            Spacer(minLength: 0)
            Text(amount).font(Fonts.hand(18)).foregroundStyle(Colors.darkGreen)
        }
        .padding(12)
        .sketchCard(lineWidth: 1.4, seed: UInt64(amount.count + 14), offset: 2)
        .accessibilityElement(children: .combine)
    }
    
    private func confirmCollect(_ dog: Dog)
    {
        alert = .confirm(tr("¿Cobrar \(dog.operation_raised.euros)?"), message: tr("Es un cobro simulado. Tendrás 15 días para subir la factura de la operación. Si no la entregas, tus donaciones se pausan."), accept: tr("Cobrar"))
        {
            collecting = dog.id
            
            Task
            {
                defer { collecting = nil }
                
                do
                {
                    try await ShelterAccountRequest.shared.collect(dog.id)
                    await store.load()
                }
                catch
                {
                    print("ERROR COLLECT:", error)
                    alert = AppAlert(title: tr("No se pudo cobrar"), message: ShelterAccountRequest.message(for: error))
                }
            }
        }
    }
}

import SwiftUI

/// Gestión de un perro: sus datos, estadísticas, operación, paseos y archivarlo.
struct ManagedDogView: View
{
    let dogId: UUID
    
    @Environment(ShelterStore.self) private var store
    @Environment(Router.self) private var router
    @Environment(\.dismiss) private var dismiss
    
    @State private var isWorking = false
    @State private var alert: AppAlert?
    
    var body: some View
    {
        ScrollView
        {
            if let dog = store.dog(dogId)
            {
                VStack(alignment: .leading, spacing: 20)
                {
                    header(dog)
                    buttons(dog)
                    DogWalkStats(dog: dog)
                    information(dog)
                    operation(dog)
                    walks
                    
                    Button("Quitar del refugio") { confirmArchive(dog) }
                        .font(Fonts.Manrope.bold(15))
                        .foregroundStyle(Colors.gray)
                        .underline()
                        .frame(maxWidth: .infinity)
                }
                .disabled(isWorking)
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
        }
        .detailScreen()
        .appAlert($alert)
    }
    
    private func header(_ dog: Dog) -> some View
    {
        HStack(spacing: 16)
        {
            DogPortrait(dog: dog, size: 104)
            
            VStack(alignment: .leading, spacing: 4)
            {
                Text(dog.name).font(Fonts.hand(30)).foregroundStyle(Colors.darkGreen).accessibilityAddTraits(.isHeader)
                Text(dog.breed).font(Fonts.Manrope.medium(15)).foregroundStyle(Colors.green)
                Text(dog.lastWalkText).font(Fonts.Manrope.medium(13)).foregroundStyle(Colors.gray)
                
                Text(dog.needText)
                    .font(Fonts.Manrope.bold(13))
                    .foregroundStyle(Colors.darkGreen)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 4)
                    .background(dog.needsWalk ? Colors.yellow : Colors.leaf, in: .capsule)
            }
        }
    }
    
    private func buttons(_ dog: Dog) -> some View
    {
        VStack(spacing: 12)
        {
            HStack(spacing: 12)
            {
                button(tr("Editar"), icon: "pencil", fill: Colors.softYellow) { router.open { DogEditorView(dog: dog) } }
                button(tr("Ver ficha"), icon: "eye", fill: .white) { if let shelter = store.shelter { router.open(dog, shelter) } }
            }
            
            if dog.needsWalk
            {
                button(tr("Ya ha salido hoy"), icon: "checkmark", fill: Colors.leaf)
                {
                    run { try await ShelterAccountRequest.shared.markWalked(dog.id) }
                }
            }
        }
    }
    
    private func information(_ dog: Dog) -> some View
    {
        let facts = [dog.ageText, dog.sexText, dog.sizeText, tr("Energía: \(dog.energyText)"), dog.status.title] + dog.personality
        
        return DetailSection(title: tr("Su información"))
        {
            FlowLayout
            {
                ForEach(facts.compactMap(\.self), id: \.self)
                {
                    Text($0)
                        .font(Fonts.Manrope.bold(13))
                        .foregroundStyle(Colors.darkGreen)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Colors.superLightGreen, in: .capsule)
                }
            }
            
            ForEach([dog.status_note, dog.description, dog.walk_tips].compactMap(\.self).filter { !$0.isEmpty }, id: \.self)
            {
                Text($0).font(Fonts.Manrope.medium(15)).foregroundStyle(Colors.green)
            }
        }
    }
    
    private func button(_ title: String, icon: String, fill: Color, action: @escaping () -> Void) -> some View
    {
        Button(action: action)
        {
            Label(title, systemImage: icon)
                .font(Fonts.Manrope.bold(15))
                .foregroundStyle(Colors.darkGreen)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .sketchCard(fill: fill, seed: UInt64(title.count + 2))
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
    
    private func operation(_ dog: Dog) -> some View
    {
        DetailSection(title: tr("Donaciones"))
        {
            if let title = dog.operation_title, let cost = dog.operation_cost
            {
                OperationCard(title: title, raised: dog.operation_raised, cost: cost, payout: store.payouts.first { $0.dog_id == dog.id && dog.operation_collected_at != nil }, isForShelter: true)
                
                if dog.operationLeft == 0, dog.operation_collected_at == nil || store.pendingInvoices.contains(where: { $0.dog_id == dog.id })
                {
                    PrimaryButton(title: tr("Ir a cobros y facturas")) { router.open { ShelterDonationsView() } }
                }
            }
            
            Text(dog.points_received == 1 ? "1 punto recibido en total" : "\(dog.points_received) puntos recibidos en total")
                .font(Fonts.Manrope.medium(15))
                .foregroundStyle(Colors.green)
        }
    }
    
    private var walks: some View
    {
        let walks = store.walks(of: dogId)
        let meters = walks.reduce(0) { $0 + $1.distance_m }
        
        return DetailSection(title: tr("Sus paseos"))
        {
            if walks.isEmpty { Text("Todavía no ha paseado con la app.").font(Fonts.Manrope.medium(15)).foregroundStyle(Colors.gray) }
            else
            {
                Text("\(walks.count) paseos · \((Double(meters) / 1000).formatted(.number.precision(.fractionLength(1)).locale(AppLanguage.shared.locale))) km")
                    .font(Fonts.Manrope.medium(15))
                    .foregroundStyle(Colors.green)
            }
            
            ForEach(walks.prefix(20)) { ShelterWalkRow(walk: $0, showsDog: false) }
        }
    }
    
    // MARK: - Actions
    private func confirmArchive(_ dog: Dog)
    {
        alert = .confirm(tr("¿Quitar a \(dog.name)?"), message: tr("Dejará de verse en la app. Sus paseos y donaciones se conservan en el historial."), accept: tr("Quitar"), isDestructive: true)
        {
            run
            {
                try await ShelterAccountRequest.shared.archiveDog(dog.id)
                dismiss()
            }
        }
    }
    
    private func run(_ action: @escaping () async throws -> Void)
    {
        isWorking = true
        
        Task
        {
            defer { isWorking = false }
            
            do
            {
                try await action()
                await store.load()
            }
            catch
            {
                print("ERROR MANAGE DOG:", error)
                alert = AppAlert(title: tr("No se pudo guardar"), message: ShelterAccountRequest.message(for: error))
            }
        }
    }
}

import SwiftUI

/// Ficha de una visita. Quien la propone puede cancelarla y el refugio, responder.
struct VisitDetailView: View
{
    private let initial: Visit
    
    @State private var answer = ""
    @State private var isWorking = false
    @State private var alert: AppAlert?
    
    @Environment(VisitStore.self) private var store
    @Environment(Router.self) private var router
    @Environment(\.dismiss) private var dismiss
    
    init(visit: Visit) { initial = visit }
    
    private var visit: Visit { store.visits.first { $0.id == initial.id } ?? initial }
    private var visitor: PublicProfile? { store.visitors[visit.user_id] }
    
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 20)
            {
                VStack(alignment: .leading, spacing: 8)
                {
                    HStack(alignment: .top)
                    {
                        Text(visit.dayText).font(Fonts.hand(26)).foregroundStyle(Colors.darkGreen).accessibilityAddTraits(.isHeader)
                        Spacer(minLength: 8)
                        VisitBadge(visit: visit).padding(.top, 6)
                    }
                    
                    Label(visit.hoursText, systemImage: "clock").font(Fonts.Manrope.bold(17)).foregroundStyle(Colors.green)
                }
                .padding(16)
                .sketchCard(fill: visit.status == .accepted ? Colors.leaf : visit.isOpen ? Colors.softYellow : .white, seed: 22)
                
                if store.isShelter
                {
                    link(tr("Quién viene"), visitor?.name ?? tr("Paseador"), detail: visitor?.city) { UserAvatar(name: visitor?.name ?? "?", url: visitor?.avatar_path.flatMap { store.avatarURLs[$0] }, size: 48) } action: { if let visitor { router.open(visitor) } }
                }
                else if let shelter = visit.shelter
                {
                    link(tr("Refugio"), shelter.name, detail: "\(shelter.address), \(shelter.city)") { ShelterPhoto(url: shelter.profile_image_url ?? shelter.banner_image_url).frame(width: 48, height: 48).clipShape(SketchShape(radius: 14, seed: 5)) } action: { router.open(shelter) }
                }
                
                if let dog = visit.dog
                {
                    link(tr("Perro"), dog.name, detail: dog.breed) { DogPortrait(dog: dog, size: 48) } action: { if let shelter = visit.shelter { router.open(dog, shelter) } }
                }
                else { text(tr("Perro"), tr("El que elija el refugio")) }
                
                if let note = visit.note { text(tr("Mensaje"), note) }
                if let answer = visit.answer { text(tr("Respuesta del refugio"), answer) }
                
                if visit.canChange { if store.isShelter { shelterActions } else { userActions } }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .scrollDismissesKeyboard(.interactively)
        .detailScreen()
        .appAlert($alert)
    }
    
    // MARK: - Datos
    private func text(_ title: String, _ value: String) -> some View
    {
        DetailSection(title: title) { Text(value).font(Fonts.Manrope.medium(16)).foregroundStyle(Colors.green) }
    }
    
    private func link(_ title: String, _ name: String, detail: String?, @ViewBuilder image: () -> some View, action: @escaping () -> Void) -> some View
    {
        DetailSection(title: title)
        {
            Button(action: action)
            {
                HStack(spacing: 12)
                {
                    image()
                    
                    VStack(alignment: .leading, spacing: 1)
                    {
                        Text(name).font(Fonts.hand(18)).foregroundStyle(Colors.darkGreen)
                        if let detail { Text(detail).font(Fonts.Manrope.medium(14)).foregroundStyle(Colors.gray) }
                    }
                    .multilineTextAlignment(.leading)
                    
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").font(.system(size: 14, weight: .bold)).foregroundStyle(Colors.darkGreen)
                }
                .padding(12)
                .sketchCard(seed: UInt64(name.count + 14))
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
    }
    
    // MARK: - Acciones
    private var userActions: some View
    {
        VStack(spacing: 18)
        {
            if visit.status == .accepted, let url = visit.shelter?.directionsURL
            {
                Link(destination: url)
                {
                    Label("Cómo llegar", systemImage: "map")
                        .font(Fonts.Manrope.bold(15))
                        .foregroundStyle(Colors.darkGreen)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .sketchCard(fill: Colors.leaf, seed: 11)
                }
            }
            
            secondary(tr("Cancelar visita"))
            {
                alert = .confirm(tr("¿Cancelar la visita?"), message: tr("El refugio verá que ya no vas."), accept: tr("Cancelar visita"), isDestructive: true)
                {
                    run(leaves: true) { try await VisitRequest.shared.cancel(visit.id) }
                }
            }
        }
    }
    
    private var shelterActions: some View
    {
        VStack(alignment: .leading, spacing: 18)
        {
            FormField(title: tr("Tu respuesta (opcional)"))
            {
                SketchTextArea(placeholder: tr("Te esperamos en la entrada..."), text: $answer, limit: 200, lines: 2...5)
            }
            
            if visit.status == .pending { PrimaryButton(title: tr("Aceptar visita"), isLoading: isWorking) { reply(true) } }
            
            secondary(visit.status == .pending ? tr("Rechazar") : tr("Anular visita"))
            {
                alert = .confirm(tr("¿Decir que no a esta visita?"), message: tr("Se lo mostraremos en su calendario."), accept: visit.status == .pending ? tr("Rechazar") : tr("Anular visita"), isDestructive: true) { reply(false) }
            }
        }
    }
    
    private func secondary(_ title: String, action: @escaping () -> Void) -> some View
    {
        Button(title, action: action)
            .font(Fonts.Manrope.bold(15))
            .foregroundStyle(Colors.gray)
            .underline()
            .disabled(isWorking)
            .frame(maxWidth: .infinity)
    }
    
    private func reply(_ accept: Bool)
    {
        run(leaves: false) { try await VisitRequest.shared.answer(visit.id, accept: accept, message: answer.trimmed) }
    }
    
    private func run(leaves: Bool, _ action: @escaping () async throws -> Void)
    {
        guard !isWorking else { return }
        isWorking = true
        
        Task
        {
            defer { isWorking = false }
            
            do
            {
                try await action()
                await store.load()
                if leaves { dismiss() }
            }
            catch
            {
                print("ERROR VISIT:", error)
                alert = AppAlert(title: tr("No se pudo guardar"), message: VisitRequest.message(for: error))
                await store.load()
            }
        }
    }
}

import SwiftUI
import UserNotifications

/// Todos los avisos de la cuenta, primero los que no se han leído.
struct NoticesView: View
{
    @Environment(NoticeStore.self) private var store
    @Environment(VisitStore.self) private var visits
    @Environment(ShelterStore.self) private var shelter: ShelterStore?
    
    /// Los que estaban sin leer al entrar: siguen marcados mientras se miran.
    @State private var fresh: Set<String> = []
    @State private var canAskPermission = false
    
    var body: some View
    {
        let notices = store.notices
        let new = notices.filter { fresh.contains($0.id) }, old = notices.filter { !fresh.contains($0.id) }
        
        ScrollView
        {
            VStack(alignment: .leading, spacing: 20)
            {
                Text("Notificaciones").font(Fonts.hand(30)).foregroundStyle(Colors.darkGreen).accessibilityAddTraits(.isHeader)
                
                if canAskPermission { permission }
                
                if !notices.isEmpty
                {
                    if !new.isEmpty { section(tr("Nuevas"), new, isNew: true) }
                    if !old.isEmpty { section(tr("Anteriores"), old, isNew: false) }
                }
                else if store.hasLoaded
                {
                    DoodleMessage(image: .dogSit, title: tr("Todo tranquilo"), message: tr("Aquí te avisaremos de lo que pase con tus perros y refugios.")).frame(maxWidth: .infinity).padding(.top, 30)
                }
                else if store.hasError
                {
                    DoodleMessage(image: .dogSearch, title: tr("No se pudo cargar"), message: tr("Revisa tu conexión e inténtalo de nuevo.")).frame(maxWidth: .infinity)
                    PrimaryButton(title: tr("Reintentar")) { Task { await load() } }
                }
                else { ProgressView().tint(Colors.darkGreen).frame(maxWidth: .infinity, minHeight: 200) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .refreshable { await load() }
        .detailScreen()
        .task
        {
            if !visits.isShelter { canAskPermission = await VisitReminders.canAsk() }
            await load()
        }
    }
    
    private func section(_ title: String, _ notices: [AppNotice], isNew: Bool) -> some View
    {
        DetailSection(title: title) { LazyVStack(spacing: 12) { ForEach(notices) { NoticeRow(notice: $0, isNew: isNew) } } }
    }
    
    /// Se explica para qué sirve antes de que iOS pida permiso.
    private var permission: some View
    {
        VStack(alignment: .leading, spacing: 12)
        {
            Text("¿Te avisamos el día antes de tus paseos?").font(Fonts.hand(19)).foregroundStyle(Colors.darkGreen)
            Text("Te llegará un aviso al iPhone aunque no tengas la app abierta.").font(Fonts.Manrope.medium(14)).foregroundStyle(Colors.green)
            
            PrimaryButton(title: tr("Activar avisos"))
            {
                Task
                {
                    await VisitReminders.ask(for: visits.visits)
                    withAnimation { canAskPermission = false }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .sketchCard(fill: Colors.softYellow, seed: 52)
    }
    
    private func load() async
    {
        async let calendar: Void = visits.load()
        async let shelter: Void? = shelter?.load()
        await store.load()
        _ = await (calendar, shelter)
        guard !Task.isCancelled else { return }
        
        fresh.formUnion(store.unread)
        store.markAllRead()
    }
}

private struct NoticeRow: View
{
    let notice: AppNotice
    let isNew: Bool
    
    @Environment(Router.self) private var router
    
    var body: some View
    {
        Button(action: open)
        {
            HStack(alignment: .top, spacing: 12)
            {
                Image(systemName: notice.icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Colors.orange)
                    .frame(width: 42, height: 42)
                    .background(isNew ? .white : notice.fill, in: .circle)
                
                VStack(alignment: .leading, spacing: 2)
                {
                    Text(notice.title).font(Fonts.hand(17)).foregroundStyle(Colors.darkGreen)
                    Text(notice.detail).font(Fonts.Manrope.medium(14)).foregroundStyle(Colors.green).lineLimit(2)
                    
                    if let date = notice.date
                    {
                        Text(date.formatted(.relative(presentation: .named).locale(AppLanguage.shared.locale))).font(Fonts.Manrope.regular(12)).foregroundStyle(Colors.gray)
                    }
                }
                .multilineTextAlignment(.leading)
                
                Spacer(minLength: 0)
                if isNew { Circle().fill(Colors.orange).frame(width: 9, height: 9).padding(.top, 6).accessibilityLabel("Sin leer") }
            }
            .padding(14)
            .sketchCard(fill: isNew ? notice.fill : .white, seed: UInt64(notice.title.count + 8))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
    
    private func open()
    {
        switch notice.target
        {
        case .visit(let visit): router.open { VisitDetailView(visit: visit) }
        case .post(let post): router.open(post)
        case .dog(let dog, let shelter): router.open(dog, shelter)
        case .donations: router.open { ShelterDonationsView() }
        case .managedDog(let id): router.open { ManagedDogView(dogId: id) }
        }
    }
}

/// Campana de la cabecera, con los avisos sin leer.
struct NoticeBell: View
{
    @Environment(NoticeStore.self) private var store
    @Environment(Router.self) private var router
    
    var body: some View
    {
        let count = store.unread.count
        
        Button { router.open { NoticesView() } } label:
        {
            Image(systemName: count > 0 ? "bell.fill" : "bell")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Colors.darkGreen)
                .symbolEffect(.bounce, value: count)
                .frame(width: 44, height: 44)
                .overlay(alignment: .topTrailing)
                {
                    if count > 0
                    {
                        Text(verbatim: count > 9 ? "9+" : "\(count)")
                            .font(Fonts.Manrope.bold(11))
                            .foregroundStyle(Colors.darkGreen)
                            .padding(.horizontal, 5)
                            .frame(minWidth: 19, minHeight: 19)
                            .background(Colors.yellow, in: .capsule)
                            .overlay { Capsule().stroke(Colors.darkGreen, lineWidth: 1.4) }
                            .offset(x: 1, y: 2)
                    }
                }
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Notificaciones")
        .accessibilityValue(count > 0 ? tr("\(count) sin leer") : "")
    }
}

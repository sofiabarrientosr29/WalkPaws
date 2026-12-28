import Foundation
import Observation

/// Reúne los avisos de la cuenta y recuerda cuáles se han leído en este iPhone.
@Observable
final class NoticeStore
{
    private let visits: VisitStore
    /// Solo en las cuentas de refugio.
    private let shelter: ShelterStore?
    
    private var walks: [Walk] = []
    private var donations: [PointDonation] = []
    private var shelterPosts: [(shelter: Shelter, post: Post)] = []
    private var myPosts: [Post] = []
    private var likes: [PostActivity] = []
    private var comments: [PostActivity] = []
    
    private var userId: UUID?
    private var readIds: Set<String> = []
    /// Cuándo se vio por primera vez lo que en Supabase no tiene fecha.
    private var firstSeen: [String: Date] = [:]
    
    private(set) var hasLoaded = false
    private(set) var hasError = false
    
    init(visits: VisitStore, shelter: ShelterStore? = nil)
    {
        self.visits = visits
        self.shelter = shelter
    }
    
    var unread: Set<String> { hasLoaded ? Set(notices.map(\.id)).subtracting(readIds) : [] }
    
    // MARK: - Carga
    /// Lo de `visits` y `shelter` lo cargan sus pantallas; aquí, lo demás.
    func load() async
    {
        do
        {
            let id = try await AuthRequest.shared.currentUserId()
            if userId != id { restore(id) }
            
            async let activity: Void = loadActivity(id)
            async let personal: Void = loadPersonal()
            _ = try await (activity, personal)
            
            hasError = false
            hasLoaded = true
        }
        catch
        {
            guard !Task.isCancelled else { return }
            print("ERROR LOAD NOTICES:", error)
            hasError = true
        }
        
        stamp()
    }
    
    private func loadPersonal() async throws
    {
        guard shelter == nil else { return }
        
        async let walks = WalkRequest.shared.getCompletedWalks()
        async let donations = PointsRequest.shared.getDonations()
        async let shelters = ShelterRequest.shared.getShelters()
        
        let followed = Dictionary(try await shelters.filter { $0.is_following == true }.map { ($0.profile_id, $0) }) { $1 }
        let posts = try await PostRequest.shared.getPosts(userIds: Array(followed.keys), from: 0, count: 15)
        
        self.walks = try await walks
        self.donations = try await donations
        shelterPosts = posts.compactMap { post in followed[post.user_id].map { ($0, post) } }
    }
    
    private func loadActivity(_ userId: UUID) async throws
    {
        let posts = try await PostRequest.shared.getPosts(userIds: [userId], from: 0, count: 30)
        async let likes = PostRequest.shared.getActivity("post_likes", postIds: posts.map(\.id), except: userId)
        async let comments = PostRequest.shared.getActivity("post_comments", postIds: posts.map(\.id), except: userId)
        
        (self.likes, self.comments) = try await (likes, comments)
        myPosts = posts
    }
    
    // MARK: - Leídos
    func markAllRead()
    {
        guard let userId, hasLoaded else { return }
        stamp()
        readIds.formUnion(notices.map(\.id))
        UserDefaults.standard.set(Array(readIds), forKey: "notices.read.\(userId)")
    }
    
    private func restore(_ id: UUID)
    {
        userId = id
        readIds = Set(UserDefaults.standard.stringArray(forKey: "notices.read.\(id)") ?? [])
        firstSeen = UserDefaults.standard.dictionary(forKey: "notices.seen.\(id)") as? [String: Date] ?? [:]
    }
    
    private func stamp()
    {
        guard let userId else { return }
        let new = undatedIds.filter { firstSeen[$0] == nil }
        guard !new.isEmpty else { return }
        
        for id in new { firstSeen[id] = .now }
        UserDefaults.standard.set(firstSeen, forKey: "notices.seen.\(userId)")
    }
    
    // MARK: - Avisos
    var notices: [AppNotice]
    {
        let list = shelter.map(shelterNotices) ?? personalNotices
        return Array((list + activityNotices).sorted { ($0.date ?? .distantFuture) > ($1.date ?? .distantFuture) }.prefix(60))
    }
    
    private func isRecent(_ date: Date, days: Double) -> Bool { Date.now.timeIntervalSince(date) < days * 86400 }
    
    private var personalNotices: [AppNotice]
    {
        reminders + answers + goals + waitingDogs + shelterPosts.filter { isRecent($0.post.created_at, days: 30) }.map
        {
            AppNotice(id: "post-\($0.post.id)", icon: "camera.fill", fill: Colors.leaf, title: tr("Nueva publicación de \($0.shelter.name)"), detail: $0.post.title, date: $0.post.created_at, target: .post($0.post))
        }
    }
    
    /// El paseo de hoy o de mañana.
    private var reminders: [AppNotice]
    {
        visits.upcoming.filter { $0.status == .accepted && $0.starts_at > .now }.compactMap
        {
            visit in
            let name = visit.shelter?.name ?? tr("Refugio"), calendar = Calendar.current
            
            let title: String? = if calendar.isDateInToday(visit.starts_at) { tr("Hoy tienes paseo") }
            else if calendar.isDateInTomorrow(visit.starts_at) { tr("Recuerda: mañana tienes paseo") }
            else { nil }
            
            guard let title else { return nil }
            return AppNotice(id: "reminder-\(visit.id)-\(calendar.startOfDay(for: .now).timeIntervalSince1970)", icon: "bell.fill", fill: Colors.softYellow, title: title, detail: "\(name) · \(visit.hoursText)", date: nil, target: .visit(visit))
        }
    }
    
    private func answerId(_ visit: Visit) -> String { "answer-\(visit.id)-\(visit.status.rawValue)" }
    private var answered: [Visit] { visits.visits.filter { ($0.status == .accepted || $0.status == .rejected) && $0.starts_at > .now } }
    
    private var answers: [AppNotice]
    {
        answered.map
        {
            visit in
            let name = visit.shelter?.name ?? tr("Refugio"), isAccepted = visit.status == .accepted
            
            return AppNotice(
                id: answerId(visit),
                icon: isAccepted ? "calendar.badge.checkmark" : "calendar.badge.minus",
                fill: isAccepted ? Colors.leaf : Colors.softOrange,
                title: isAccepted ? tr("\(name) ha aceptado tu visita") : tr("\(name) no puede recibirte ese día"),
                detail: visit.shortText,
                date: firstSeen[answerId(visit)] ?? .now,
                target: .visit(visit)
            )
        }
    }
    
    private func goalId(_ dog: Dog) -> String { "goal-\(dog.id)-\(dog.operation_title ?? "")" }
    
    /// Perros a los que se ha donado y que ya tienen su operación pagada.
    private var goalDogs: [Dog]
    {
        var seen: Set<UUID> = []
        return donations.compactMap(\.dog).filter { $0.operationLeft == 0 && seen.insert($0.id).inserted }
    }
    
    private var goals: [AppNotice]
    {
        goalDogs.compactMap
        {
            dog in
            guard let shelter = dog.shelter else { return nil }
            return AppNotice(id: goalId(dog), icon: "party.popper.fill", fill: Colors.softOrange, title: tr("¡\(dog.name) ha llegado al 100 %!"), detail: tr("Gracias a tus donaciones se ha conseguido su operación."), date: firstSeen[goalId(dog)] ?? .now, target: .dog(dog, shelter))
        }
    }
    
    /// Los que has paseado este último mes y ya les toca salir otra vez.
    private var waitingDogs: [AppNotice]
    {
        var seen: Set<UUID> = []
        
        return walks.filter { isRecent($0.started_at, days: 30) }.compactMap
        {
            walk in
            guard let dog = walk.dog, let shelter = walk.shelter, let last = dog.last_walk_at, dog.archived_at == nil, dog.needsWalk, seen.insert(dog.id).inserted else { return nil }
            return AppNotice(id: "dog-\(dog.id)-\(last.timeIntervalSince1970)", icon: "pawprint.fill", fill: Colors.softYellow, title: tr("\(dog.name) tiene ganas de pasear contigo"), detail: dog.lastWalkText, date: last.addingTimeInterval(dog.daysBetweenWalks * 86400), target: .dog(dog, shelter))
        }
    }
    
    private var activityNotices: [AppNotice]
    {
        let posts = Dictionary(myPosts.map { ($0.id, $0) }) { $1 }
        
        let liked: [AppNotice] = Dictionary(grouping: likes, by: \.post_id).compactMap
        {
            id, list in
            guard let post = posts[id], let last = list.map(\.created_at).max(), isRecent(last, days: 30) else { return nil }
            return AppNotice(id: "likes-\(id)-\(list.count)", icon: "heart.fill", fill: Colors.softOrange, title: list.count == 1 ? tr("A 1 persona le gusta tu publicación") : tr("A \(list.count) personas les gusta tu publicación"), detail: post.title, date: last, target: .post(post))
        }
        
        return liked + comments.filter { isRecent($0.created_at, days: 30) }.compactMap
        {
            comment in
            posts[comment.post_id].map { AppNotice(id: "comment-\($0.id)-\(comment.created_at.timeIntervalSince1970)", icon: "bubble.left.fill", fill: Colors.leaf, title: tr("Nuevo comentario en tu publicación"), detail: comment.body ?? $0.title, date: comment.created_at, target: .post($0)) }
        }
    }
    
    // MARK: - Refugio
    private func cancelId(_ visit: Visit) -> String { "cancel-\(visit.id)" }
    private var cancelled: [Visit] { visits.visits.filter { $0.status == .cancelled && $0.starts_at > .now } }
    
    private func shelterNotices(_ store: ShelterStore) -> [AppNotice]
    {
        let name = { (visit: Visit) in self.visits.visitors[visit.user_id]?.name ?? tr("Paseador") }
        
        let requests = visits.unanswered.map
        {
            AppNotice(id: "request-\($0.id)", icon: "calendar.badge.clock", fill: Colors.softYellow, title: tr("\(name($0)) quiere venir a pasear"), detail: $0.shortText, date: nil, target: .visit($0))
        }
        
        let cancellations = cancelled.map
        {
            AppNotice(id: cancelId($0), icon: "calendar.badge.minus", fill: Colors.softOrange, title: tr("\(name($0)) ha cancelado su visita"), detail: $0.shortText, date: firstSeen[cancelId($0)] ?? .now, target: .visit($0))
        }
        
        let goals = store.collectableDogs.map
        {
            AppNotice(id: goalId($0), icon: "party.popper.fill", fill: Colors.softOrange, title: tr("¡\($0.name) ha llegado al 100 %!"), detail: tr("Ya puedes cobrar su operación."), date: firstSeen[goalId($0)] ?? .now, target: .donations)
        }
        
        let invoices = store.pendingInvoices.map
        {
            AppNotice(id: "invoice-\($0.id)-\($0.isOverdue)", icon: "doc.text.fill", fill: $0.isOverdue ? Colors.softOrange : Colors.softYellow, title: $0.isOverdue ? tr("Factura atrasada") : tr("Factura pendiente"), detail: $0.title, date: $0.isOverdue ? $0.invoice_due_at : $0.collected_at, target: .donations)
        }
        
        let received: [AppNotice] = store.donations.filter { isRecent($0.created_at, days: 14) }.compactMap
        {
            donation in
            guard let dog = store.dog(donation.dog_id) else { return nil }
            return AppNotice(id: "donation-\(donation.id)", icon: "gift.fill", fill: Colors.leaf, title: donation.points == 1 ? tr("\(dog.name) ha recibido 1 punto") : tr("\(dog.name) ha recibido \(donation.points) puntos"), detail: tr("Alguien ha donado para ayudarle."), date: donation.created_at, target: .managedDog(dog.id))
        }
        
        return requests + cancellations + goals + invoices + received
    }
    
    private var undatedIds: [String]
    {
        if let shelter { return cancelled.map(cancelId) + shelter.collectableDogs.map(goalId) }
        return answered.map(answerId) + goalDogs.map(goalId)
    }
}

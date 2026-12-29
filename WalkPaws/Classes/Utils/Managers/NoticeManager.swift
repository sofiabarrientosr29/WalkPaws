import Foundation
import Observation

/// Reúne los avisos de la cuenta y recuerda cuáles se han leído en este iPhone.
@MainActor
@Observable
final class NoticeManager
{
    private(set) static var shared = NoticeManager()
    static func reset() { shared = NoticeManager() }
    
    private let visits = VisitManager.shared
    /// Solo en las cuentas de refugio.
    private var shelter: ShelterManager? { AppSingleton.shared.isShelter ? store : nil }
    private let store = ShelterManager.shared
    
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
    
    var unread: Set<String> { hasLoaded ? Set(notices.map(\.id)).subtracting(readIds) : [] }
    
    // MARK: - Carga
    /// Lo de `visits` y `shelter` lo cargan sus pantallas; aquí, lo demás.
    func load() async
    {
        do
        {
            let id = try await AuthRequest().getUserId()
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
            hasError = true
        }
        
        stamp()
    }
    
    private func loadPersonal() async throws
    {
        guard shelter == nil else { return }
        
        async let walks = WalkRequest().getCompletedWalks()
        async let donations = PointsRequest().getDonations()
        async let shelters = ShelterRequest().getShelters()
        
        let followed = Dictionary(try await shelters.filter { $0.isFollowing == true }.map { ($0.profileId, $0) }) { $1 }
        let posts = try await PostRequest().getPosts(userIds: Array(followed.keys), from: 0, count: 15)
        
        self.walks = try await walks
        self.donations = try await donations
        shelterPosts = posts.compactMap { post in followed[post.userId].map { ($0, post) } }
    }
    
    private func loadActivity(_ userId: UUID) async throws
    {
        let posts = try await PostRequest().getPosts(userIds: [userId], from: 0, count: 30)
        async let likes = PostRequest().getActivity("post_likes", postIds: posts.map(\.id), except: userId)
        async let comments = PostRequest().getActivity("post_comments", postIds: posts.map(\.id), except: userId)
        
        (self.likes, self.comments) = try await (likes, comments)
        myPosts = posts
    }
    
    // MARK: - Leídos
    func markAllRead()
    {
        guard let userId, hasLoaded else { return }
        stamp()
        readIds.formUnion(notices.map(\.id))
        UserDefaults.standard.set(Array(readIds), forKey: Keys.noticesRead(userId))
    }
    
    private func restore(_ id: UUID)
    {
        userId = id
        readIds = Set(UserDefaults.standard.stringArray(forKey: Keys.noticesRead(id)) ?? [])
        firstSeen = UserDefaults.standard.dictionary(forKey: Keys.noticesSeen(id)) as? [String: Date] ?? [:]
    }
    
    private func stamp()
    {
        guard let userId else { return }
        let new = undatedIds.filter { firstSeen[$0] == nil }
        guard !new.isEmpty else { return }
        
        for id in new { firstSeen[id] = .now }
        UserDefaults.standard.set(firstSeen, forKey: Keys.noticesSeen(userId))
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
        reminders + answers + goals + waitingDogs + shelterPosts.filter { isRecent($0.post.createdAt, days: 30) }.map
        {
            AppNotice(id: "post-\($0.post.id)", icon: "camera.fill", fill: Colors.leaf, title: .newPostFrom($0.shelter.name), detail: $0.post.title, date: $0.post.createdAt, target: .post($0.post))
        }
    }
    
    /// El paseo de hoy o de mañana.
    private var reminders: [AppNotice]
    {
        visits.upcoming.filter { $0.status == .accepted && $0.startsAt > .now }.compactMap
        {
            visit in
            let name = visit.shelter?.name ?? tr(.shelter), calendar = Calendar.current
            
            let title: LocalizedStringResource? = if calendar.isDateInToday(visit.startsAt) { .walkToday }
            else if calendar.isDateInTomorrow(visit.startsAt) { .walkTomorrow }
            else { nil }
            
            guard let title else { return nil }
            return AppNotice(id: "reminder-\(visit.id)-\(calendar.startOfDay(for: .now).timeIntervalSince1970)", icon: "bell.fill", fill: Colors.softYellow, title: title, detail: "\(name) · \(visit.hoursText)", date: nil, target: .visit(visit))
        }
    }
    
    private func answerId(_ visit: Visit) -> String { "answer-\(visit.id)-\(visit.status.rawValue)" }
    private var answered: [Visit] { visits.visits.filter { ($0.status == .accepted || $0.status == .rejected) && $0.startsAt > .now } }
    
    private var answers: [AppNotice]
    {
        answered.map
        {
            visit in
            let name = visit.shelter?.name ?? tr(.shelter), isAccepted = visit.status == .accepted
            
            return AppNotice(
                id: answerId(visit),
                icon: isAccepted ? "calendar.badge.checkmark" : "calendar.badge.minus",
                fill: isAccepted ? Colors.leaf : Colors.softOrange,
                title: isAccepted ? .visitAccepted(name) : .visitDeclinedBy(name),
                detail: visit.shortText,
                date: firstSeen[answerId(visit)] ?? .now,
                target: .visit(visit)
            )
        }
    }
    
    private func goalId(_ dog: Dog) -> String { "goal-\(dog.id)-\(dog.operationTitle ?? "")" }
    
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
            return AppNotice(id: goalId(dog), icon: "party.popper.fill", fill: Colors.softOrange, title: .dogReachedGoal(dog.name), detail: tr(.operationFundedThanks), date: firstSeen[goalId(dog)] ?? .now, target: .dog(dog, shelter))
        }
    }
    
    /// Los que has paseado este último mes y ya les toca salir otra vez.
    private var waitingDogs: [AppNotice]
    {
        var seen: Set<UUID> = []
        
        return walks.filter { isRecent($0.startedAt, days: 30) }.compactMap
        {
            walk in
            guard let dog = walk.dog, let shelter = walk.shelter, let last = dog.lastWalkAt, dog.archivedAt == nil, dog.needsWalk, seen.insert(dog.id).inserted else { return nil }
            return AppNotice(id: "dog-\(dog.id)-\(last.timeIntervalSince1970)", icon: "pawprint.fill", fill: Colors.softYellow, title: .shelterMissesYou(dog.name), detail: tr(dog.lastWalkText), date: last.addingTimeInterval(dog.daysBetweenWalks * 86400), target: .dog(dog, shelter))
        }
    }
    
    private var activityNotices: [AppNotice]
    {
        let posts = Dictionary(myPosts.map { ($0.id, $0) }) { $1 }
        
        let liked: [AppNotice] = Dictionary(grouping: likes, by: \.postId).compactMap
        {
            id, list in
            guard let post = posts[id], let last = list.map(\.createdAt).max(), isRecent(last, days: 30) else { return nil }
            return AppNotice(id: "likes-\(id)-\(list.count)", icon: "heart.fill", fill: Colors.softOrange, title: list.count == 1 ? .personLikesPost : .peopleLikePost(list.count), detail: post.title, date: last, target: .post(post))
        }
        
        return liked + comments.filter { isRecent($0.createdAt, days: 30) }.compactMap
        {
            comment in
            posts[comment.postId].map { AppNotice(id: "comment-\($0.id)-\(comment.createdAt.timeIntervalSince1970)", icon: "bubble.left.fill", fill: Colors.leaf, title: .newCommentOnPost, detail: comment.body ?? $0.title, date: comment.createdAt, target: .post($0)) }
        }
    }
    
    // MARK: - Refugio
    private func cancelId(_ visit: Visit) -> String { "cancel-\(visit.id)" }
    private var cancelled: [Visit] { visits.visits.filter { $0.status == .cancelled && $0.startsAt > .now } }
    
    private func shelterNotices(_ store: ShelterManager) -> [AppNotice]
    {
        let name = { (visit: Visit) in self.visits.visitors[visit.userId]?.name ?? tr(.walker) }
        
        let requests = visits.unanswered.map
        {
            AppNotice(id: "request-\($0.id)", icon: "calendar.badge.clock", fill: Colors.softYellow, title: .visitWanted(name($0)), detail: $0.shortText, date: nil, target: .visit($0))
        }
        
        let cancellations = cancelled.map
        {
            AppNotice(id: cancelId($0), icon: "calendar.badge.minus", fill: Colors.softOrange, title: .visitCancelledBy(name($0)), detail: $0.shortText, date: firstSeen[cancelId($0)] ?? .now, target: .visit($0))
        }
        
        let goals = store.collectableDogs.map
        {
            AppNotice(id: goalId($0), icon: "party.popper.fill", fill: Colors.softOrange, title: .dogReachedGoal($0.name), detail: tr(.canCollectOperation), date: firstSeen[goalId($0)] ?? .now, target: .donations)
        }
        
        let invoices = store.pendingInvoices.map
        {
            AppNotice(id: "invoice-\($0.id)-\($0.isOverdue)", icon: "doc.text.fill", fill: $0.isOverdue ? Colors.softOrange : Colors.softYellow, title: $0.isOverdue ? .overdueInvoice : .pendingInvoice, detail: $0.title, date: $0.isOverdue ? $0.invoiceDueAt : $0.collectedAt, target: .donations)
        }
        
        let received: [AppNotice] = store.donations.filter { isRecent($0.createdAt, days: 14) }.compactMap
        {
            donation in
            guard let dog = store.dog(donation.dogId) else { return nil }
            return AppNotice(id: "donation-\(donation.id)", icon: "gift.fill", fill: Colors.leaf, title: donation.points == 1 ? .dogReceivedOne(dog.name) : .dogReceivedCount(dog.name, donation.points), detail: tr(.someoneDonatedToHelp), date: donation.createdAt, target: .managedDog(dog.id))
        }
        
        return requests + cancellations + goals + invoices + received
    }
    
    private var undatedIds: [String]
    {
        if let shelter { return cancelled.map(cancelId) + shelter.collectableDogs.map(goalId) }
        return answered.map(answerId) + goalDogs.map(goalId)
    }
}

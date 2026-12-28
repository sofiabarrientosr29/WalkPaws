import SwiftUI

/// Lista de reseñas de un refugio o de un perro, con el botón para escribir la propia.
struct ReviewsSection: View
{
    let subject: ReviewRequest.Subject
    let name: String
    /// Si no se puede opinar todavía, explica por qué.
    var lockedMessage: String?
    var onLoad: ([Review]) -> Void = { _ in }
    
    @State private var reviews: [Review] = []
    @State private var authors: [UUID: PublicProfile] = [:]
    @State private var currentUserId: UUID?
    @State private var isLoading = true
    @State private var hasError = false
    
    @Environment(Router.self) private var router
    @Environment(AppSession.self) private var session
    
    private var myReview: Review?
    {
        reviews.first { $0.user_id == currentUserId }
    }
    
    var body: some View
    {
        DetailSection(title: tr("Reseñas"))
        {
            if isLoading
            {
                ProgressView().tint(Colors.darkGreen).frame(maxWidth: .infinity)
            }
            else if hasError
            {
                message(tr("No se pudieron cargar las reseñas."))
            }
            else
            {
                if !session.isShelter
                {
                    if let lockedMessage { message(lockedMessage) }
                    else { editButton }
                }
                
                if reviews.isEmpty { message(tr("Todavía no tiene reseñas.")) }
                
                ForEach(reviews) { card($0) }
            }
        }
        .task { await load() }
    }
    
    private func message(_ text: String) -> some View
    {
        Text(text)
            .font(Fonts.Manrope.medium(15))
            .foregroundStyle(Colors.gray)
    }
    
    private var editButton: some View
    {
        Button { router.open { ReviewEditorView(subject: subject, name: name, review: myReview, onChange: load) } } label:
        {
            Label(myReview == nil ? "Escribir reseña" : "Editar mi reseña", systemImage: "pencil")
                .font(Fonts.Manrope.bold(15))
                .foregroundStyle(Colors.darkGreen)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .sketchCard(fill: Colors.softYellow, seed: 19)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .padding(.bottom, 6)
    }
    
    private func card(_ review: Review) -> some View
    {
        let author = authors[review.user_id]
        
        return VStack(alignment: .leading, spacing: 6)
        {
            Button { if let author { router.open(author) } } label:
            {
                Text(review.user_id == currentUserId ? tr("Tú") : author?.name ?? tr("Usuario de WalkPaws"))
                    .font(Fonts.hand(16))
                    .foregroundStyle(Colors.darkGreen)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .allowsHitTesting(author != nil)
            
            HStack
            {
                StarsRow(rating: review.rating)
                
                Spacer()
                
                if let date = review.created_at
                {
                    Text(date, format: .dateTime.day().month().year())
                        .font(Fonts.Manrope.regular(12))
                        .foregroundStyle(Colors.gray)
                }
            }
            
            if let comment = review.comment, !comment.isEmpty
            {
                Text(comment).font(Fonts.Manrope.medium(14)).foregroundStyle(Colors.darkGreen)
            }
        }
        .padding(14)
        .sketchCard(seed: 17)
    }
    
    private func load() async
    {
        do
        {
            currentUserId = try await AuthRequest.shared.currentUserId()
            reviews = try await ReviewRequest.shared.getReviews(subject)
            hasError = false
            onLoad(reviews)
            
            // Sin los nombres, las reseñas se leen igual.
            let profiles = (try? await ProfileRequest.shared.getProfiles(reviews.map(\.user_id))) ?? []
            authors = Dictionary(uniqueKeysWithValues: profiles.map { ($0.id, $0) })
        }
        catch
        {
            guard !Task.isCancelled else { return }
            print("ERROR LOAD REVIEWS:", error)
            hasError = true
        }
        
        isLoading = false
    }
}

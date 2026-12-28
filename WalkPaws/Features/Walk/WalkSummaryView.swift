import SwiftUI

struct WalkSummaryView: View
{
    let summary: WalkSession.Summary
    let onClose: () -> Void
    
    @State private var hasPosted = false
    @State private var alert: AppAlert?
    
    @Environment(WalkSession.self) private var session
    @Environment(Router.self) private var router
    
    private var duration: String
    {
        let seconds = (summary.walk.ended_at ?? .now).timeIntervalSince(summary.walk.started_at)
        return Duration.seconds(max(0, seconds)).formatted(.time(pattern: seconds >= 3600 ? .hourMinuteSecond : .minuteSecond))
    }
    
    var body: some View
    {
        ScrollView
        {
            VStack(spacing: 18)
            {
                DogPortrait(dog: summary.dog, size: 150)
                    .padding(.top, 6)
                
                VStack(spacing: 2)
                {
                    Text("¡Gran paseo!")
                        .font(Fonts.hand(32))
                        .foregroundStyle(Colors.darkGreen)
                        .accessibilityAddTraits(.isHeader)
                    
                    Text("\(summary.dog.name) ya tiene su paseo registrado")
                        .font(Fonts.Manrope.medium(16))
                        .foregroundStyle(Colors.green)
                }
                
                HStack(spacing: 12)
                {
                    stat(duration, tr("Tiempo"), fill: Colors.superLightGreen)
                    stat((Double(summary.walk.distance_m) / 1000).formatted(.number.precision(.fractionLength(2)).locale(AppLanguage.shared.locale)), tr("Kilómetros"), fill: Colors.softOrange)
                    stat("+\(summary.walk.points)", tr("Puntos"), fill: Colors.softYellow)
                }
                
                if summary.route.count > 1
                {
                    RouteMap(route: summary.route, shelter: summary.shelter)
                }
                
                if hasPosted
                {
                    Label("Publicado en Social", systemImage: "checkmark.circle.fill")
                        .font(Fonts.Manrope.bold(15))
                        .foregroundStyle(Colors.green)
                }
                else
                {
                    Button { post() } label:
                    {
                        Label("Publicar este paseo", systemImage: "camera.fill")
                            .font(Fonts.Manrope.bold(16))
                            .foregroundStyle(Colors.darkGreen)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .sketchCard(fill: Colors.softYellow, seed: 19)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                }
                
                PrimaryButton(title: tr("Listo"), action: onClose)
                
                Button("Dejar una reseña de \(summary.dog.name)") { router.open { WalkReviewView(dog: summary.dog) } }
                    .font(Fonts.Manrope.bold(15))
                    .foregroundStyle(Colors.darkGreen)
                    .underline()
            }
            .padding(20)
        }
        .appAlert($alert)
        .task { offerPost() }
    }
    
    /// Al terminar, Supabase devuelve el paseo sin el perro ni el refugio.
    private var postWalk: Walk
    {
        Walk(id: summary.walk.id, started_at: summary.walk.started_at, ended_at: summary.walk.ended_at, distance_m: summary.walk.distance_m, points: summary.walk.points, dog: summary.dog, shelter: summary.shelter)
    }
    
    private func post()
    {
        router.open { CreatePostView(walk: postWalk) { hasPosted = true } }
    }
    
    private func offerPost()
    {
        guard summary.offersPost else { return }
        session.summary?.offersPost = false
        
        alert = AppAlert(
            title: tr("¡Has finalizado el paseo!"),
            message: tr("\(summary.dog.name) se lo ha pasado genial. ¿Quieres hacer una publicación sobre este paseo?"),
            image: .dogWalk,
            actions: [
                AppAlert.Action(title: tr("Crear publicación")) { post() },
                AppAlert.Action(title: tr("Ahora no"), style: .cancel)
            ]
        )
    }
    
    private func stat(_ value: String, _ title: String, fill: Color) -> some View
    {
        VStack(spacing: 0)
        {
            Text(value)
                .font(Fonts.hand(24))
                .foregroundStyle(Colors.darkGreen)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            
            Text(title).font(Fonts.Manrope.medium(12)).foregroundStyle(Colors.green)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .padding(.horizontal, 6)
        .sketchCard(fill: fill, seed: UInt64(title.count + 60))
        .accessibilityElement(children: .combine)
    }
}

/// Si ya había opinado de este perro, abre su reseña para editarla.
private struct WalkReviewView: View
{
    let dog: Dog
    
    @State private var review: Review?
    @State private var hasLoaded = false
    
    var body: some View
    {
        Group
        {
            if hasLoaded { ReviewEditorView(subject: .dog(dog.id), name: dog.name, review: review) }
            else { ProgressView().tint(Colors.darkGreen).detailScreen() }
        }
        .task
        {
            if let userId = try? await AuthRequest.shared.currentUserId()
            {
                review = (try? await ReviewRequest.shared.getReviews(.dog(dog.id)))?.first { $0.user_id == userId }
            }
            
            hasLoaded = true
        }
    }
}

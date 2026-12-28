import SwiftUI

/// Perfil de otra persona: solo lo que ella comparte.
struct UserProfileView: View
{
    private enum Tab: CaseIterable
    {
        case posts, reviews, walks
        
        var title: String
        {
            switch self
            {
            case .posts: tr("Publicaciones")
            case .reviews: tr("Reseñas")
            case .walks: tr("Paseos")
            }
        }
    }
    
    @State private var profile: PublicProfile
    @State private var posts: SocialViewModel
    @State private var tab: Tab = .posts
    @State private var reviews: [UserReview] = []
    @State private var walks: [Walk] = []
    @State private var avatarURL: URL?
    @State private var currentUserId: UUID?
    @Environment(AppSession.self) private var session
    
    @State private var isFollowing: Bool?
    @State private var counts: ProfileRequest.Counts?
    @State private var isUpdatingFollow = false
    @State private var isLoading = true
    @State private var hasError = false
    @State private var alert: AppAlert?
    
    init(profile: PublicProfile)
    {
        _profile = State(initialValue: profile)
        _posts = State(initialValue: SocialViewModel(userId: profile.id))
    }
    
    var body: some View
    {
        ScrollView
        {
            VStack(spacing: 20)
            {
                header
                
                HStack(spacing: 10)
                {
                    ForEach(Tab.allCases, id: \.self)
                    {
                        item in
                        Button { tab = item } label: { SketchChip(title: item.title, isOn: tab == item) }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(tab == item ? .isSelected : [])
                    }
                }
                .minimumScaleFactor(0.8)
                
                content
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .detailScreen()
        .refreshable { await load() }
        .task { await load() }
        .appAlert($alert)
    }
    
    private var header: some View
    {
        VStack(spacing: 0)
        {
            Color.clear
                .frame(height: 96)
                .overlay { Image("img_user_placeholder").resizable().scaledToFill() }
                .clipShape(SketchShape(radius: 18, seed: 5))
                .accessibilityHidden(true)
            
            UserAvatar(name: profile.name, url: avatarURL, size: 92).padding(.top, -48)
            
            Text(profile.name)
                .font(Fonts.hand(25))
                .foregroundStyle(Colors.darkGreen)
                .multilineTextAlignment(.center)
                .padding(.top, 8)
                .accessibilityAddTraits(.isHeader)
            
            ProfileIntro(city: profile.city, bio: profile.bio)
            FollowCounts(counts: counts).padding(.top, 12)
            
            if let currentUserId
            {
                if currentUserId == profile.id
                {
                    Text("Así ven los demás tu perfil").font(Fonts.Manrope.medium(14)).foregroundStyle(Colors.green).padding(.top, 4)
                }
                else if let isFollowing, !session.isShelter
                {
                    FollowButton(isFollowing: isFollowing, isLoading: isUpdatingFollow, action: toggleFollow).padding(.top, 12)
                }
            }
        }
        .padding(12)
        .padding(.bottom, 6)
        .sketchCard(seed: 41)
    }
    
    // MARK: - Tabs
    @ViewBuilder
    private var content: some View
    {
        if isLoading
        {
            ProgressView().tint(Colors.darkGreen).padding(.top, 40)
        }
        else if hasError || posts.hasError
        {
            DoodleMessage(image: .dogSearch, title: tr("Hemos perdido el rastro"), message: tr("No se pudo cargar este perfil. Desliza hacia abajo para reintentar."))
        }
        else
        {
            switch tab
            {
            case .posts:
                if posts.posts.isEmpty { DoodleMessage(image: .dogSit, title: tr("Aún no hay publicaciones"), message: tr("Aquí saldrán las que comparta.")) }
                PostList(viewModel: posts, opensAuthor: false)
                
            case .reviews:
                if reviews.isEmpty { DoodleMessage(image: .dogSit, title: tr("Aún no hay reseñas"), message: tr("Aquí saldrán las que escriba.")) }
                LazyVStack(spacing: 14) { ForEach(reviews) { card($0) } }
                
            case .walks:
                if !profile.walks_public
                {
                    DoodleMessage(image: .dogWalk, title: tr("Paseos privados"), message: currentUserId == profile.id ? tr("Solo tú ves tu historial. Puedes cambiarlo en los ajustes de tu perfil.") : tr("Esta persona no comparte su historial de paseos."))
                }
                else if walks.isEmpty
                {
                    DoodleMessage(image: .dogWalk, title: tr("Aún no hay paseos"), message: tr("Aquí saldrán los que termine."))
                }
                
                LazyVStack(spacing: 14) { ForEach(walks) { WalkRow(walk: $0) } }
            }
        }
    }
    
    private func card(_ review: UserReview) -> some View
    {
        VStack(alignment: .leading, spacing: 6)
        {
            Text(review.subject).font(Fonts.hand(18)).foregroundStyle(Colors.darkGreen)
            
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
    
    // MARK: - Data
    private func load() async
    {
        do
        {
            let id = profile.id
            currentUserId = try await AuthRequest.shared.currentUserId()
            if let fresh = try await ProfileRequest.shared.getProfiles([id]).first { profile = fresh }
            
            async let reviews = ReviewRequest.shared.getReviews(by: id)
            async let walks = profile.walks_public ? WalkRequest.shared.getPublicWalks(of: id) : []
            async let following = ProfileRequest.shared.getFollowingIds()
            async let loadPosts: Void = posts.load()
            
            (self.reviews, self.walks) = try await (reviews, walks)
            isFollowing = try await following.contains(id)
            await loadPosts
            counts = try? await ProfileRequest.shared.getCounts(id)
            
            if let path = profile.avatar_path { avatarURL = try? await PostRequest.shared.getAvatarURLs([path])[path] }
            hasError = false
        }
        catch
        {
            guard !Task.isCancelled else { return }
            print("ERROR LOAD USER PROFILE:", error)
            hasError = true
        }
        
        isLoading = false
    }
    
    private func toggleFollow()
    {
        guard let wasFollowing = isFollowing, !isUpdatingFollow else { return }
        isUpdatingFollow = true
        
        Task
        {
            defer { isUpdatingFollow = false }
            
            do
            {
                if wasFollowing { try await ProfileRequest.shared.unfollowUser(profile.id) }
                else { try await ProfileRequest.shared.followUser(profile.id) }
                isFollowing = !wasFollowing
                counts = try? await ProfileRequest.shared.getCounts(profile.id)
            }
            catch
            {
                print("ERROR FOLLOW USER:", error)
                alert = AppAlert(title: tr("No se pudo"), message: tr("Revisa tu conexión e inténtalo de nuevo."))
            }
        }
    }
}

/// Ciudad y presentación, si las ha escrito.
struct ProfileIntro: View
{
    let city: String?
    let bio: String?
    
    var body: some View
    {
        VStack(spacing: 6)
        {
            if let city
            {
                HStack(spacing: 3)
                {
                    Image("icn_location").resizable().scaledToFit().frame(width: 15, height: 15).accessibilityHidden(true)
                    Text(city).font(Fonts.Manrope.medium(14)).foregroundStyle(Colors.gray)
                }
            }
            
            if let bio
            {
                Text(bio).font(Fonts.Manrope.medium(15)).foregroundStyle(Colors.green).multilineTextAlignment(.center)
            }
        }
        .padding(.top, city == nil && bio == nil ? 0 : 6)
        .padding(.horizontal, 10)
    }
}

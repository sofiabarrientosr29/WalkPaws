import SwiftUI

/// Las personas que sigo o que me siguen. Solo la ve cada uno en su perfil.
struct FollowListView: View
{
    enum Kind { case followers, following }
    
    let kind: Kind
    
    @Environment(Router.self) private var router
    
    @State private var profiles: [PublicProfile]?
    @State private var avatarURLs: [String: URL] = [:]
    @State private var hasError = false
    
    var body: some View
    {
        ScrollView
        {
            LazyVStack(alignment: .leading, spacing: 14)
            {
                Text(kind == .followers ? "Seguidores" : "Siguiendo")
                    .font(Fonts.hand(28))
                    .foregroundStyle(Colors.darkGreen)
                    .accessibilityAddTraits(.isHeader)
                
                if hasError
                {
                    DoodleMessage(image: .dogSearch, title: tr("No se pudo cargar"), message: tr("Revisa tu conexión."))
                }
                else if let profiles
                {
                    if profiles.isEmpty
                    {
                        DoodleMessage(image: .dogSit, title: tr("Aún no hay nadie"), message: kind == .followers ? tr("Aquí verás a quienes te sigan.") : tr("Busca a otras personas y síguelas para ver sus paseos."))
                            .frame(maxWidth: .infinity)
                    }
                    
                    ForEach(profiles) { row($0) }
                }
                else { ProgressView().tint(Colors.darkGreen).frame(maxWidth: .infinity).padding(.top, 60) }
            }
            .padding(20)
        }
        .detailScreen()
        .task { await load() }
    }
    
    private func row(_ profile: PublicProfile) -> some View
    {
        Button { router.open(profile) } label:
        {
            HStack(spacing: 12)
            {
                UserAvatar(name: profile.name, url: profile.avatar_path.flatMap { avatarURLs[$0] }, size: 50)
                
                VStack(alignment: .leading, spacing: 0)
                {
                    Text(profile.name).font(Fonts.hand(18)).foregroundStyle(Colors.darkGreen)
                    if let city = profile.city { Text(city).font(Fonts.Manrope.medium(13)).foregroundStyle(Colors.gray) }
                }
                .lineLimit(1)
                
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.system(size: 14, weight: .bold)).foregroundStyle(Colors.green)
            }
            .padding(12)
            .sketchCard(seed: UInt64(profile.name.count + 20))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
    
    private func load() async
    {
        do
        {
            let list = switch kind
            {
            case .followers: try await ProfileRequest.shared.getFollowers()
            case .following: try await ProfileRequest.shared.getProfiles(Array(ProfileRequest.shared.getFollowingIds())).sorted { $0.name < $1.name }
            }
            
            profiles = list
            hasError = false
            avatarURLs = (try? await PostRequest.shared.getAvatarURLs(list.compactMap(\.avatar_path))) ?? [:]
        }
        catch
        {
            guard !Task.isCancelled else { return }
            print("ERROR LOAD FOLLOWS:", error)
            hasError = profiles == nil
        }
    }
}

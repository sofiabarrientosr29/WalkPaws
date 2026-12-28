import SwiftUI

/// Número de seguidores y seguidos. En el perfil propio abren la lista.
struct FollowCounts: View
{
    let counts: ProfileRequest.Counts?
    var onOpen: ((FollowListView.Kind) -> Void)?
    
    var body: some View
    {
        HStack(spacing: 26)
        {
            item(counts?.followers, tr("Seguidores"), .followers)
            item(counts?.following, tr("Siguiendo"), .following)
        }
        .allowsHitTesting(onOpen != nil)
    }
    
    private func item(_ value: Int?, _ title: String, _ kind: FollowListView.Kind) -> some View
    {
        Button { onOpen?(kind) } label:
        {
            VStack(spacing: 0)
            {
                Text(value.map { $0.formatted(.number.locale(AppLanguage.shared.locale)) } ?? "–").font(Fonts.hand(20)).foregroundStyle(Colors.darkGreen)
                Text(title).font(Fonts.Manrope.medium(13)).foregroundStyle(Colors.green)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
}

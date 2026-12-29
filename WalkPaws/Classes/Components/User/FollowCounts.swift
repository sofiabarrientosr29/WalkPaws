import SwiftUI

/// Número de seguidores y seguidos. En el perfil propio abren la lista.
struct FollowCounts: View
{
    let counts: FollowTotals?
    var onOpen: ((FollowKind) -> Void)?
    
    var body: some View
    {
        HStack(spacing: 26)
        {
            item(counts?.followers, .followers, .followers)
            item(counts?.following, .following, .following)
        }
        .allowsHitTesting(onOpen != nil)
    }
    
    private func item(_ value: Int?, _ title: LocalizedStringResource, _ kind: FollowKind) -> some View
    {
        Button { onOpen?(kind) } label:
        {
            VStack(spacing: 0)
            {
                Text(value.map { $0.formatted(.number.locale(LanguageManager.shared.locale)) } ?? "–").style(Styles.card)
                Text(title).style(Styles.text4)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
}

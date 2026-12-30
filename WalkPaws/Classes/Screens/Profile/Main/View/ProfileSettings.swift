import SwiftUI

struct ProfileSettings: View
{
    @ObservedObject var state: ProfileState
    let profile: Profile
    let onWalksPublic: (Bool) -> Void
    let onBlocked: () -> Void
    let onReports: () -> Void
    
    var body: some View
    {
        VStack(alignment: .leading, spacing: 14)
        {
            Text(.settings)
                .style(Styles.section)
                .accessibilityAddTraits(.isHeader)
            
            Toggle(isOn: Binding(get: { state.walksPublic ?? profile.walksPublic }, set: onWalksPublic))
            {
                VStack(alignment: .leading, spacing: 2)
                {
                    Text(.publicWalks).style(Styles.value)
                    
                    Text(.publicWalksInfo)
                        .style(Styles.detail3)
                }
            }
            .tint(Colors.orange)
            .disabled(state.walksPublic != nil)
            
            LanguageRow()
            SettingsLink(title: .blockedAccounts, action: onBlocked)
            if state.isAdmin { SettingsLink(title: .reports, action: onReports) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .sketchCard(seed: 47)
    }
}

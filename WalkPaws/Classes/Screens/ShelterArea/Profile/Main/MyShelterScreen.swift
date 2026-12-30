import SwiftUI

/// Ficha del refugio y ajustes.
struct MyShelterScreen: View
{
    @StateObject var viewModel = MyShelterViewModel()
    @Binding var isScrolled: Bool
    
    
    // MARK: - Body
    var body: some View
    {
        ShelterSectionScreen(viewModel: viewModel, isScrolled: $isScrolled)
        {
            MyShelterView(
                onEdit: viewModel.edit,
                onShelter: viewModel.openShelter,
                onDonations: viewModel.openDonations,
                onMessages: viewModel.openMessages,
                onFollows: viewModel.openFollows,
                onLogout: viewModel.confirmLogout
            )
        }
    }
}


struct MyShelterView: View
{
    var onEdit: () -> Void = {}
    var onShelter: (Shelter) -> Void = { _ in }
    var onDonations: () -> Void = {}
    var onMessages: () -> Void = {}
    var onFollows: (UUID, FollowKind) -> Void = { _, _ in }
    var onLogout: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        if let shelter = ShelterManager.shared.shelter
        {
            VStack(spacing: 18)
            {
                header(shelter)
                
                button(.viewAsOthers, icon: .icnEye, fill: .white) { onShelter(shelter) }
                button(.donationsAndInvoices, icon: .icnGift, fill: .white) { onDonations() }
                
                VStack(spacing: 14)
                {
                    LanguageRow()
                    SettingsLink(title: .blockedAccounts) { onFollows(shelter.profileId, .blocked) }
                }
                .padding(16)
                .sketchCard(seed: 47)
                
                LogoutButton(action: onLogout).padding(.top, 8)
            }
        }
    }
    
    /// La portada ocupa todo el ancho, sin los márgenes de la sección.
    private func header(_ shelter: Shelter) -> some View
    {
        ProfileCover
        {
            ShelterPhoto(url: shelter.bannerImageUrl ?? shelter.profileImageUrl)
        }
        photo:
        {
            UserAvatar(name: shelter.name, url: shelter.profileImageUrl.flatMap(URL.init(string:)), size: Constants.profilePhotoSize)
        }
        content:
        {
            ProfileName(name: shelter.name, place: "\(shelter.address), \(shelter.city)")
            
            Label { Text(.verifiedShelter) } icon: { Image(.icnVerified).iconSize(17) }
                .style(Styles.fieldLabel)
                .padding(.top, 6)
            
            ProfileStats(items: [
                ProfileStat(icon: .icnPawFill, value: ShelterManager.shared.dogs.count, title: .dogs),
                ProfileStat(icon: .icnPeople, value: ShelterManager.shared.followers, title: .followers) { onFollows(shelter.profileId, .followers) },
                ProfileStat(icon: .icnWalk, value: ShelterManager.shared.dogs.reduce(0) { $0 + $1.walksCount }, title: .walks)
            ])
            .padding(.top, 16)
            
            HStack(spacing: 14)
            {
                ProfileButton(title: .editProfile, icon: .icnPencil, action: onEdit)
                ProfileButton(title: .messages, icon: .icnComment, isFilled: true, action: onMessages)
            }
            .padding(.top, 16)
        }
        .padding(.horizontal, -20)
        .padding(.top, -8)
    }
    
    private func button(_ title: LocalizedStringResource, icon: ImageResource, fill: Color, action: @escaping () -> Void) -> some View
    {
        Button(action: action)
        {
            Label(title, image: icon)
                .style(Styles.value)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .sketchCard(fill: fill, seed: UInt64(title.key.count))
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}


// MARK: - Preview
#Preview { MyShelterView() }

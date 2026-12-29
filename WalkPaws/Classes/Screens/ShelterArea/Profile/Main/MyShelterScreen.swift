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
    var onLogout: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        if let shelter = ShelterManager.shared.shelter
        {
            VStack(spacing: 18)
            {
                ShelterPhoto(url: shelter.bannerImageUrl ?? shelter.profileImageUrl)
                    .frame(height: 170)
                    .clipShape(SketchShape(radius: 22, seed: 14))
                    .overlay { SketchShape(radius: 22, seed: 14).stroke(Colors.darkGreen, lineWidth: 2) }
                
                VStack(spacing: 4)
                {
                    Text(shelter.name).style(Styles.title3).accessibilityAddTraits(.isHeader)
                    Text(verbatim: "\(shelter.address), \(shelter.city)").style(Styles.detail2)
                    
                    Label(.verifiedShelter, systemImage: "checkmark.seal.fill")
                        .style(Styles.fieldLabel)
                        .padding(.top, 4)
                }
                .multilineTextAlignment(.center)
                
                button(.editInformation, icon: "pencil", fill: Colors.softYellow) { onEdit() }
                button(.viewAsOthers, icon: "eye", fill: .white) { onShelter(shelter) }
                button(.donationsAndInvoices, icon: "gift.fill", fill: .white) { onDonations() }
                
                LanguageRow().padding(16).sketchCard(seed: 47)
                LogoutButton(action: onLogout).padding(.top, 8)
            }
        }
    }
    
    private func button(_ title: LocalizedStringResource, icon: String, fill: Color, action: @escaping () -> Void) -> some View
    {
        Button(action: action)
        {
            Label(title, systemImage: icon)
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

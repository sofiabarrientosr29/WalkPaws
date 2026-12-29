import SwiftUI

/// Panel del refugio: avisos, perros que necesitan salir y accesos rápidos.
struct ShelterHomeScreen: View
{
    @StateObject var viewModel = ShelterHomeViewModel()
    @Binding var isScrolled: Bool
    let onDogs: () -> Void
    let onWalks: () -> Void
    
    
    // MARK: - Body
    var body: some View
    {
        ShelterSectionScreen(viewModel: viewModel, isScrolled: $isScrolled)
        {
            ShelterHomeView(
                onDogs: onDogs,
                onWalks: onWalks,
                onAddDog: viewModel.addDog,
                onPost: viewModel.createPost,
                onDonations: viewModel.openDonations,
                onManagedDog: viewModel.openManagedDog
            )
        }
    }
}


struct ShelterHomeView: View
{
    var onDogs: () -> Void = {}
    var onWalks: () -> Void = {}
    var onAddDog: () -> Void = {}
    var onPost: () -> Void = {}
    var onDonations: () -> Void = {}
    var onManagedDog: (Dog) -> Void = { _ in }
    
    
    // MARK: - Body
    var body: some View
    {
        VStack(alignment: .leading, spacing: 22)
        {
            VStack(alignment: .leading, spacing: 0)
            {
                Text(.hello).style(Styles.text1)
                Text(ShelterManager.shared.shelter?.name ?? "").style(Styles.title3).accessibilityAddTraits(.isHeader)
            }
            
            ShelterHomeNotices(onDonations: onDonations)
            
            HStack(spacing: 12)
            {
                stat(ShelterManager.shared.dogs.count, .dogs, fill: Colors.leaf, action: onDogs)
                stat(ShelterManager.shared.walks.filter(\.isOngoing).count, .outWalking, fill: Colors.softYellow, action: onWalks)
                stat(ShelterManager.shared.walksThisWeek, .walksIn7Days, fill: Colors.softOrange, action: onWalks)
            }
            
            HStack(spacing: 12)
            {
                shortcut(.addDog, icon: "plus") { onAddDog() }
                shortcut(.post, icon: "camera.fill") { onPost() }
            }
            
            shortcut(.donationsAndInvoices, icon: "gift.fill") { onDonations() }
            
            DetailSection(title: .needAWalk)
            {
                if ShelterManager.shared.dogs.isEmpty
                {
                    DoodleMessage(image: .dogSit, title: .addYourFirstDog, message: .walkersCanMeetDog)
                }
                else if ShelterManager.shared.waitingDogs.isEmpty
                {
                    Text(.allDogsWalked)
                        .style(Styles.text2)
                }
                
                ForEach(ShelterManager.shared.waitingDogs)
                {
                    dog in
                    Button { onManagedDog(dog) } label: { ManagedDogRow(dog: dog) }
                        .buttonStyle(.plain)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private func stat(_ value: Int, _ title: LocalizedStringResource, fill: Color, action: @escaping () -> Void) -> some View
    {
        Button(action: action)
        {
            VStack(spacing: 2)
            {
                Text(value, format: .number).font(Fonts.hand(26)).foregroundStyle(Colors.darkGreen).contentTransition(.numericText())
                Text(title).style(Styles.text5).multilineTextAlignment(.center).lineLimit(2, reservesSpace: true)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .sketchCard(fill: fill, seed: UInt64(title.key.count + 60))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
    
    private func shortcut(_ title: LocalizedStringResource, icon: String, action: @escaping () -> Void) -> some View
    {
        Button(action: action)
        {
            Label(title, systemImage: icon)
                .style(Styles.button)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .sketchCard(seed: UInt64(title.key.count + 5))
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}


// MARK: - Preview
#Preview { ShelterHomeView() }

import SwiftUI

/// Todas las donaciones del refugio o, al abrir una recaudación, las de ese perro con sus donantes.
struct DonationHistoryScreen: View
{
    @StateObject var viewModel: DonationHistoryViewModel
    
    
    // MARK: - Init
    init(dogId: UUID? = nil)
    {
        _viewModel = StateObject(wrappedValue: DonationHistoryViewModel(dogId: dogId))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            DonationHistoryView(
                state: viewModel.state,
                onRefresh: viewModel.load,
                onDog: viewModel.openDogDonations,
                onProfile: viewModel.openProfile
            )
        }
    }
}


struct DonationHistoryView: View
{
    @ObservedObject var state: DonationHistoryState
    var onRefresh: () async -> Void = {}
    var onDog: (UUID) -> Void = { _ in }
    var onProfile: (PublicProfile) -> Void = { _ in }
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            LazyVStack(alignment: .leading, spacing: 12)
            {
                header
                filters.padding(.vertical, 6)
                
                if state.donations.isEmpty
                {
                    DoodleMessage(image: .dogSit, title: .noDonationsYet, message: .donationsWillAppearHere)
                        .frame(maxWidth: .infinity)
                }
                else if state.sort == .donors
                {
                    ForEach(Array(state.donors.enumerated()), id: \.element.id) { donor($1, position: $0 + 1) }
                }
                else { ForEach(state.donations) { donation($0) } }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .refreshable { await onRefresh() }
        .detailScreen()
    }
    
    // MARK: - Sections
    @ViewBuilder
    private var header: some View
    {
        Text(state.dog.map { .donationsForDog($0.name) } ?? .donations)
            .style(Styles.title3)
            .accessibilityAddTraits(.isHeader)
        
        if let dog = state.dog, let title = dog.operationTitle, let cost = dog.operationCost
        {
            OperationCard(title: title, raised: dog.operationRaised, cost: cost, payout: state.store.payout(of: dog), isForShelter: true)
        }
    }
    
    private var filters: some View
    {
        ScrollView(.horizontal, showsIndicators: false)
        {
            HStack(spacing: 10)
            {
                ForEach(DonationSort.allCases, id: \.self)
                {
                    item in
                    Button { state.sort = item } label: { SketchChip(title: item.title, isOn: state.sort == item) }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(state.sort == item ? .isSelected : [])
                }
            }
            .padding(.vertical, 2)
        }
        .scrollClipDisabled()
    }
    
    // MARK: - Rows
    private func donor(_ donor: Donor, position: Int) -> some View
    {
        let profile = state.store.people[donor.id]
        
        return Button { if let profile { onProfile(profile) } } label:
        {
            DonationHistoryRow(
                title: profile?.name ?? tr(.walkpawsUser),
                detail: tr(donor.count == 1 ? .oneDonation : .donationsCount(donor.count)),
                amount: donor.points.pointsText,
                position: position
            )
            {
                UserAvatar(name: profile?.name ?? "?", url: state.store.avatarURL(of: profile), size: 44)
            }
        }
        .buttonStyle(.plain)
    }
    
    /// En la lista general manda el perro; en la de un perro, quién ha donado.
    private func donation(_ donation: ShelterDonation) -> some View
    {
        let profile = state.store.people[donation.userId], dog = state.store.dog(donation.dogId)
        let name = profile?.name ?? tr(.walkpawsUser)
        let date = donation.createdAt.formatted(.dateTime.day().month(.abbreviated).year().locale(LanguageManager.shared.locale))
        
        return Button { if state.dogId == nil { onDog(donation.dogId) } else if let profile { onProfile(profile) } } label:
        {
            DonationHistoryRow(
                title: state.dogId == nil ? dog?.name ?? tr(.dog) : name,
                detail: state.dogId == nil ? "\(name) · \(date)" : date,
                amount: donation.points.pointsText
            )
            {
                if state.dogId == nil, let dog { DogPortrait(dog: dog, size: 44) }
                else { UserAvatar(name: name, url: state.store.avatarURL(of: profile), size: 44) }
            }
        }
        .buttonStyle(.plain)
    }
}


// MARK: - Preview
#Preview { DonationHistoryView(state: DonationHistoryState()) }

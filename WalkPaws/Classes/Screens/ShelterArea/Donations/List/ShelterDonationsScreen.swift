import SwiftUI

/// Recaudaciones, cobros ficticios y facturas.
struct ShelterDonationsScreen: View
{
    @StateObject var viewModel = ShelterDonationsViewModel()
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            ShelterDonationsView(
                state: viewModel.state,
                onRefresh: viewModel.load,
                onCollect: viewModel.confirmCollect,
                onInvoice: viewModel.sendInvoice
            )
        }
    }
}


struct ShelterDonationsView: View
{
    @ObservedObject var state: ShelterDonationsState
    var onRefresh: () async -> Void = {}
    var onCollect: (Dog) -> Void = { _ in }
    var onInvoice: (OperationPayout) -> Void = { _ in }
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 22)
            {
                Text(.donations).style(Styles.title3).accessibilityAddTraits(.isHeader)
                
                Text(.simulationInfo)
                    .style(Styles.detail2)
                
                if state.store.payouts.isEmpty, state.store.donations.isEmpty, state.store.raisingDogs.isEmpty, state.store.collectableDogs.isEmpty
                {
                    DoodleMessage(image: .dogSit, title: .noDonationsYet, message: .addOperationInfo)
                        .frame(maxWidth: .infinity)
                }
                
                if !state.store.collectableDogs.isEmpty { DetailSection(title: .readyToCollect) { ForEach(state.store.collectableDogs) { collectable($0) } } }
                if !state.store.pendingInvoices.isEmpty { DetailSection(title: .invoicesToSubmit) { ForEach(state.store.pendingInvoices) { InvoiceCard(state: state, payout: $0, onInvoice: onInvoice) } } }
                
                if !state.store.raisingDogs.isEmpty
                {
                    DetailSection(title: .raisingMoney)
                    {
                        ForEach(state.store.raisingDogs)
                        {
                            dog in
                            OperationCard(title: "\(dog.name) · \(dog.operationTitle ?? "")", raised: dog.operationRaised, cost: dog.operationCost ?? 1, isForShelter: true)
                        }
                    }
                }
                
                let done = state.store.payouts.filter { !$0.isPending }
                if !done.isEmpty { DetailSection(title: .collectedAndInvoiced) { ForEach(done) { row($0.dogId, $0.title, $0.amount.euros, date: $0.collectedAt) } } }
                
                if !state.store.donations.isEmpty
                {
                    DetailSection(title: .latestDonations)
                    {
                        LazyVStack(spacing: 10)
                        {
                            ForEach(state.store.donations.prefix(30)) { row($0.dogId, nil, $0.points.pointsText, date: $0.createdAt) }
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .refreshable { await onRefresh() }
        .detailScreen()
    }
    
    private func collectable(_ dog: Dog) -> some View
    {
        VStack(spacing: 12)
        {
            OperationCard(title: "\(dog.name) · \(dog.operationTitle ?? "")", raised: dog.operationRaised, cost: dog.operationCost ?? 1, isForShelter: true)
            PrimaryButton(title: .collectAmount(dog.operationRaised.euros), isLoading: state.collecting == dog.id) { onCollect(dog) }
        }
    }
    
    private func row(_ dogId: UUID, _ detail: String?, _ amount: String, date: Date) -> some View
    {
        HStack(spacing: 12)
        {
            let dog = state.store.dog(dogId)
            if let dog { DogPortrait(dog: dog, size: 44) }
            
            VStack(alignment: .leading, spacing: 0)
            {
                Text(dog?.name ?? tr(.dog)).style(Styles.cellTitleSmall)
                if let detail { Text(detail).style(Styles.text4) }
                Text(date, format: .dateTime.day().month(.wide)).style(Styles.date)
            }
            .lineLimit(1)
            
            Spacer(minLength: 0)
            Text(amount).style(Styles.cellTitle)
        }
        .padding(12)
        .sketchCard(lineWidth: 1.4, seed: UInt64(amount.count + 14), offset: 2)
        .accessibilityElement(children: .combine)
    }
}


// MARK: - Preview
#Preview { ShelterDonationsView(state: ShelterDonationsState()) }

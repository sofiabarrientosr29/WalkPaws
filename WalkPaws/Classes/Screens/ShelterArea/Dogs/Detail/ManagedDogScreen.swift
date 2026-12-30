import SwiftUI

/// Gestión de un perro: sus datos, estadísticas, operación, paseos y archivarlo.
struct ManagedDogScreen: View
{
    @StateObject var viewModel: ManagedDogViewModel
    
    
    // MARK: - Init
    init(dogId: UUID)
    {
        _viewModel = StateObject(wrappedValue: ManagedDogViewModel(dogId: dogId))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            ManagedDogView(
                state: viewModel.state,
                onEdit: viewModel.edit,
                onPreview: viewModel.preview,
                onWalked: viewModel.markWalked,
                onDonations: viewModel.openDonations,
                onDonors: viewModel.openDogDonations,
                onArchive: viewModel.confirmArchive,
                onWalk: viewModel.openWalk
            )
        }
    }
}


struct ManagedDogView: View
{
    @ObservedObject var state: ManagedDogState
    var onEdit: (Dog) -> Void = { _ in }
    var onPreview: (Dog) -> Void = { _ in }
    var onWalked: (Dog) -> Void = { _ in }
    var onDonations: () -> Void = {}
    var onDonors: (UUID) -> Void = { _ in }
    var onArchive: (Dog) -> Void = { _ in }
    var onWalk: (ShelterWalk) -> Void = { _ in }
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            if let dog = state.store.dog(state.dogId)
            {
                VStack(alignment: .leading, spacing: 20)
                {
                    ManagedDogHeader(dog: dog)
                    buttons(dog)
                    DogWalkStats(dog: dog)
                    ManagedDogInfo(dog: dog)
                    ManagedDogOperation(state: state, dog: dog, onDonations: onDonations) { onDonors(dog.id) }
                    ManagedDogWalks(state: state, onWalk: onWalk)
                    
                    Button(.removeFromTheShelter) { onArchive(dog) }
                        .style(Styles.link)
                        .underline()
                        .frame(maxWidth: .infinity)
                }
                .disabled(state.isWorking)
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
        }
        .detailScreen()
    }
    
    private func buttons(_ dog: Dog) -> some View
    {
        VStack(spacing: 12)
        {
            HStack(spacing: 12)
            {
                button(.edit, icon: .icnPencil, fill: Colors.softYellow) { onEdit(dog) }
                button(.viewPage, icon: .icnEye, fill: .white) { onPreview(dog) }
            }
            
            if dog.needsWalk
            {
                button(.alreadyWentOutToday, icon: .icnCheck, fill: Colors.leaf) { onWalked(dog) }
            }
        }
    }
    
    private func button(_ title: LocalizedStringResource, icon: ImageResource, fill: Color, action: @escaping () -> Void) -> some View
    {
        Button(action: action)
        {
            Label(title, image: icon)
                .style(Styles.button)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .sketchCard(fill: fill, seed: UInt64(title.key.count + 2))
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}


// MARK: - Preview
#Preview { ManagedDogView(state: ManagedDogState()) }

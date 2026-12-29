import SwiftUI

struct ManagedDogsScreen: View
{
    @StateObject var viewModel = ManagedDogsViewModel()
    @Binding var isScrolled: Bool
    
    
    // MARK: - Body
    var body: some View
    {
        ShelterSectionScreen(viewModel: viewModel, isScrolled: $isScrolled)
        {
            ManagedDogsView(
                state: viewModel.state,
                onAddDog: viewModel.addDog,
                onManagedDog: viewModel.openManagedDog
            )
        }
    }
}


struct ManagedDogsView: View
{
    @ObservedObject var state: ManagedDogsState
    var onAddDog: () -> Void = {}
    var onManagedDog: (Dog) -> Void = { _ in }
    
    
    // MARK: - Body
    var body: some View
    {
        VStack(alignment: .leading, spacing: 14)
        {
            HStack
            {
                Text(.myDogs).style(Styles.title3).accessibilityAddTraits(.isHeader)
                Spacer()
                Button { onAddDog() } label: { CircleIcon(systemName: "plus", fill: Colors.softYellow) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(.addDog)
            }
            
            ScrollView(.horizontal, showsIndicators: false)
            {
                HStack(spacing: 10)
                {
                    ForEach(ManagedDogFilter.allCases, id: \.self)
                    {
                        item in
                        Button { state.filter = item } label: { SketchChip(title: item.title, isOn: state.filter == item) }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(state.filter == item ? .isSelected : [])
                    }
                }
                .padding(.vertical, 2)
            }
            .scrollClipDisabled()
            
            if state.dogs.isEmpty
            {
                DoodleMessage(image: .dogSit, title: state.store.dogs.isEmpty ? .addYourFirstDog : .noneForNow, message: state.store.dogs.isEmpty ? .walkersCanMeetDog : .tryAnotherFilter)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 20)
            }
            
            ForEach(state.dogs)
            {
                dog in
                Button { onManagedDog(dog) } label: { ManagedDogRow(dog: dog) }
                    .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}


// MARK: - Preview
#Preview { ManagedDogsView(state: ManagedDogsState()) }

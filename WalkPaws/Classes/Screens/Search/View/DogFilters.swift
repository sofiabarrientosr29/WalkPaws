import SwiftUI

/// Filtros del buscador de perros.
struct DogFilters: Equatable
{
    var size: DogSize?
    var energy: DogEnergy?
    var city: String?
    var onlyAvailable = false
    var onlyOperation = false
    
    var isEmpty: Bool { self == DogFilters() }
    
    func matches(_ dog: Dog) -> Bool
    {
        (size == nil || dog.size == size)
            && (energy == nil || dog.energy == energy)
            && (city == nil || dog.shelter?.city == city)
            && (!onlyAvailable || dog.canWalk)
            && (!onlyOperation || (dog.operationLeft ?? 0) > 0)
    }
}

struct DogFilterBar: View
{
    @Binding var filters: DogFilters
    let cities: [String]
    
    var body: some View
    {
        ScrollView(.horizontal, showsIndicators: false)
        {
            HStack(spacing: 10)
            {
                if !filters.isEmpty
                {
                    Button { filters = DogFilters() } label:
                    {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(Colors.darkGreen)
                            .frame(width: 36, height: 36)
                            .background(Colors.yellow, in: .circle)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(.clearFilters)
                }
                
                toggle(.availablePlural, icon: "pawprint", isOn: $filters.onlyAvailable)
                toggle(.needHelp, icon: "cross.case", isOn: $filters.onlyOperation)
                menu(.size, all: .all, options: DogSize.allCases, title: \.title, selection: $filters.size)
                menu(.energy, all: .allFeminine, options: DogEnergy.allCases, title: \.title, selection: $filters.energy)
                menu(.city, all: .allCities, options: cities, title: { .text($0) }, selection: $filters.city)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 2)
        }
    }
    
    private func toggle(_ title: LocalizedStringResource, icon: String, isOn: Binding<Bool>) -> some View
    {
        Button { isOn.wrappedValue.toggle() } label: { SketchChip(title: title, icon: icon, isOn: isOn.wrappedValue) }
            .buttonStyle(.plain)
            .accessibilityAddTraits(isOn.wrappedValue ? .isSelected : [])
    }
    
    private func menu<Option: Hashable>(_ name: LocalizedStringResource, all: LocalizedStringResource, options: [Option], title: @escaping (Option) -> LocalizedStringResource, selection: Binding<Option?>) -> some View
    {
        Menu
        {
            Picker(name, selection: selection)
            {
                Text(all).tag(Option?.none)
                ForEach(options, id: \.self) { Text(title($0)).tag(Option?.some($0)) }
            }
        }
        label: { SketchChip(title: selection.wrappedValue.map(title) ?? name, icon: "chevron.down", isOn: selection.wrappedValue != nil) }
    }
}

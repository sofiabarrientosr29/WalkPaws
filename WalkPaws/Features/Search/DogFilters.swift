import SwiftUI

/// Filtros del buscador de perros.
struct DogFilters: Equatable
{
    var size: Dog.Size?
    var energy: Dog.Energy?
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
                    .accessibilityLabel("Quitar filtros")
                }
                
                toggle(tr("Disponibles"), icon: "pawprint", isOn: $filters.onlyAvailable)
                toggle(tr("Necesitan ayuda"), icon: "cross.case", isOn: $filters.onlyOperation)
                menu(tr("Tamaño"), all: tr("Todos"), options: Dog.Size.allCases, title: \.title, selection: $filters.size)
                menu(tr("Energía"), all: tr("Todas"), options: Dog.Energy.allCases, title: \.title, selection: $filters.energy)
                menu(tr("Ciudad"), all: tr("Todas las ciudades"), options: cities, title: \.self, selection: $filters.city)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 2)
        }
    }
    
    private func toggle(_ title: String, icon: String, isOn: Binding<Bool>) -> some View
    {
        Button { isOn.wrappedValue.toggle() } label: { SketchChip(title: title, icon: icon, isOn: isOn.wrappedValue) }
            .buttonStyle(.plain)
            .accessibilityAddTraits(isOn.wrappedValue ? .isSelected : [])
    }
    
    private func menu<Option: Hashable>(_ name: String, all: String, options: [Option], title: KeyPath<Option, String>, selection: Binding<Option?>) -> some View
    {
        Menu
        {
            Picker(name, selection: selection)
            {
                Text(all).tag(Option?.none)
                ForEach(options, id: \.self) { Text($0[keyPath: title]).tag(Option?.some($0)) }
            }
        }
        label: { SketchChip(title: selection.wrappedValue?[keyPath: title] ?? name, icon: "chevron.down", isOn: selection.wrappedValue != nil) }
    }
}

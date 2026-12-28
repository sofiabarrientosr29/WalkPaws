import SwiftUI

struct ShelterFilterBar: View
{
    @Binding var filters: ShelterFilters
    let cities: [String]
    var options: [ShelterFilter] = [.nearby, .following, .topRated, .withDogs]
    var onSelect: (ShelterFilter) -> Void = { _ in }
    
    var body: some View
    {
        ScrollView(.horizontal, showsIndicators: false)
        {
            HStack(spacing: 10)
            {
                if !filters.isEmpty
                {
                    Button { filters = ShelterFilters() } label:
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
                
                cityMenu
                
                ForEach(options, id: \.self)
                {
                    filter in
                    let isOn = filters.options.contains(filter)
                    
                    Button
                    {
                        filters.toggle(filter)
                        if filters.options.contains(filter) { onSelect(filter) }
                    }
                    label: { SketchChip(title: filter.title, icon: filter.icon, isOn: isOn) }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 2)
        }
    }
    
    private var cityMenu: some View
    {
        Menu
        {
            Picker("Ciudad", selection: $filters.city)
            {
                Text("Todas las ciudades").tag(String?.none)
                ForEach(cities, id: \.self) { Text($0).tag(String?.some($0)) }
            }
        }
        label:
        {
            SketchChip(title: filters.city ?? tr("Ciudad"), icon: "chevron.down", isOn: filters.city != nil)
        }
    }
}

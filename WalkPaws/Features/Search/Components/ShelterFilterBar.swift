import SwiftUI

struct ShelterFilterBar: View
{
    @Bindable var viewModel: SearchViewModel
    
    var body: some View
    {
        ScrollView(.horizontal, showsIndicators: false)
        {
            HStack(spacing: 10)
            {
                if viewModel.hasFilters
                {
                    Button { viewModel.clearFilters() } label:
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
                
                ForEach(ShelterFilter.allCases, id: \.self)
                {
                    filter in
                    let isOn = viewModel.filters.contains(filter)
                    
                    Button { viewModel.toggle(filter) } label: { chip(filter.title, icon: filter.icon, isOn: isOn) }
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
            Picker("Ciudad", selection: $viewModel.city)
            {
                Text("Todas las ciudades").tag(String?.none)
                ForEach(viewModel.cities, id: \.self) { Text($0).tag(String?.some($0)) }
            }
        }
        label:
        {
            chip(viewModel.city ?? "Ciudad", icon: "chevron.down", isOn: viewModel.city != nil)
        }
    }
    
    private func chip(_ title: String, icon: String, isOn: Bool) -> some View
    {
        HStack(spacing: 6)
        {
            Image(systemName: icon).font(.system(size: 12, weight: .bold))
            Text(title).font(Fonts.Manrope.bold(14))
        }
        .foregroundStyle(isOn ? Colors.beis : Colors.darkGreen)
        .padding(.horizontal, 14)
        .frame(height: 38)
        .sketchCard(fill: isOn ? Colors.darkGreen : .white, lineWidth: 1.4, radius: 19, seed: UInt64(title.count), offset: isOn ? 0 : 2)
        .contentShape(.capsule)
    }
}

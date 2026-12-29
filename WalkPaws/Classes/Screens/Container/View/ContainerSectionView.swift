import SwiftUI

/// Barra de abajo con las secciones.
struct ContainerSectionView: View
{
    let sections: [ContainerSection]
    let selected: ContainerSection
    let onSelect: (ContainerSection) -> Void
    
    var body: some View
    {
        HStack(spacing: 0)
        {
            ForEach(sections) { item($0) }
        }
        .padding(.top, 10)
        .padding(.horizontal, 4)
        .background { Colors.beis.ignoresSafeArea(edges: .bottom) }
        .overlay(alignment: .top) { Colors.leaf.frame(height: 1) }
    }
    
    private func item(_ section: ContainerSection) -> some View
    {
        let isSelected = section == selected
        
        return Button { onSelect(section) } label:
        {
            VStack(spacing: 3)
            {
                (isSelected ? section.selected : section.image)
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(isSelected ? Colors.darkGreen : Colors.lightGreenFooter)
                    .frame(width: 30, height: 30)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 3)
                    .background
                    {
                        if isSelected { SketchShape(radius: 18, seed: 6, wobble: 1.8).fill(Colors.leaf) }
                    }
                
                Text(section.title)
                    .font(Fonts.Manrope.bold(12))
                    .foregroundStyle(isSelected ? Colors.darkGreen : Colors.lightGreenFooter)
            }
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

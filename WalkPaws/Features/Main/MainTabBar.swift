import SwiftUI

struct MainTabBar<Tab: TabItem>: View
{
    @Binding var selection: Tab
    
    var body: some View
    {
        HStack(spacing: 0)
        {
            ForEach(Tab.allCases, id: \.self) { item($0) }
        }
        .padding(.top, 10)
        .padding(.horizontal, 4)
        .background { Colors.beis.ignoresSafeArea(edges: .bottom) }
        .overlay(alignment: .top) { Colors.leaf.frame(height: 1) }
    }
    
    private func item(_ tab: Tab) -> some View
    {
        let isSelected = tab == selection
        
        return Button { selection = tab } label:
        {
            VStack(spacing: 3)
            {
                tab.icon(isSelected: isSelected)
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
                
                Text(tab.title)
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

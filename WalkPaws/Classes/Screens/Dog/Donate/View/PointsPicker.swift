import SwiftUI

struct PointsPicker: View
{
    @ObservedObject var state: DonatePointsState
    let balance: Int
    
    var body: some View
    {
        VStack(spacing: 14)
        {
            HStack(spacing: 22)
            {
                stepButton("minus", label: .removeOnePoint, isEnabled: state.points > 1) { state.points -= 1 }
                
                Text(state.points, format: .number)
                    .font(Fonts.hand(48))
                    .foregroundStyle(Colors.darkGreen)
                    .contentTransition(.numericText())
                    .frame(minWidth: 100)
                
                stepButton("plus", label: .addOnePoint, isEnabled: state.points < balance) { state.points += 1 }
            }
            
            HStack(spacing: 10)
            {
                ForEach([10, 25, 50].filter { $0 < balance }, id: \.self)
                {
                    value in
                    chip(.text(value.formatted(.number.locale(LanguageManager.shared.locale))), isOn: state.points == value) { state.points = value }
                }
                
                chip(balance == state.dog.operationLeft ? .whatsLeft : .all, isOn: state.points == balance) { state.points = balance }
            }
        }
        .animation(.snappy, value: state.points)
        .disabled(state.isSending)
        .frame(maxWidth: .infinity)
        .padding(18)
        .sketchCard(fill: Colors.softYellow, seed: 37)
    }
    
    private func stepButton(_ icon: String, label: LocalizedStringResource, isEnabled: Bool, action: @escaping () -> Void) -> some View
    {
        Button(action: action)
        {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Colors.beis)
                .frame(width: 46, height: 46)
                .background(Colors.orange, in: SketchShape(radius: 23, seed: 3))
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.4)
        .accessibilityLabel(label)
    }
    
    private func chip(_ title: LocalizedStringResource, isOn: Bool, action: @escaping () -> Void) -> some View
    {
        Button(action: action)
        {
            Text(title)
                .font(Fonts.Manrope.bold(14))
                .foregroundStyle(isOn ? Colors.beis : Colors.darkGreen)
                .padding(.horizontal, 16)
                .frame(height: 38)
                .sketchCard(fill: isOn ? Colors.darkGreen : .white, lineWidth: 1.4, radius: 19, seed: UInt64(title.key.count), offset: isOn ? 0 : 2)
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
    }
}

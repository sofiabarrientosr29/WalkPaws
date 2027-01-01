import SwiftUI

struct PointsPicker: View
{
  @ObservedObject var state: DonatePointsState
  let balance: Int
  
  @FocusState private var isTyping: Bool
  
  @State private var text = ""
  
  var body: some View
  {
    VStack(spacing: 14)
    {
      HStack(spacing: 22)
      {
        stepButton(.icnMinus, label: .removeOnePoint, isEnabled: state.points > 1) { state.points -= 1 }
        
        TextField(.typeYourPoints, text: $text, prompt: Text(verbatim: "0").foregroundStyle(Colors.lightGreyGreen))
          .style(Styles.title1.size(44))
          .tint(Colors.orange)
          .keyboardType(.numberPad)
          .multilineTextAlignment(.center)
          .focused($isTyping)
          .onChange(of: text) { readText() }
          .onChange(of: state.points, initial: true) { showPoints() }
          .frame(width: 130, height: 68)
          .sketchCard(stroke: isTyping ? Colors.orange : Colors.darkGreen, radius: 18, seed: 15, offset: 0)
        
        stepButton(.icnPlus, label: .addOnePoint, isEnabled: state.points < balance) { state.points += 1 }
      }
      
      HStack(spacing: 10)
      {
        ForEach([10, 25, 50, 100].filter { $0 < balance }.suffix(3), id: \.self)
        {
          value in
          chip(.text(value.formatted(.number.locale(LanguageManager.shared.locale))), isOn: state.points == value) { choose(value) }
        }
        
        chip(balance == state.dog.operationLeft ? .whatsLeft : .all, isOn: state.points == balance) { choose(balance) }
      }
    }
    .animation(.snappy, value: state.points)
    .disabled(state.isSending)
    .frame(maxWidth: .infinity)
    .padding(18)
    .sketchCard(fill: Colors.softYellow, seed: 37)
  }
  
  /// Solo deja números, y nunca más de los que tiene.
  private func readText()
  {
    state.points = min(Int(text.filter(\.isNumber).prefix(6)) ?? 0, balance)
    showPoints()
  }
  
  private func showPoints()
  {
    let points = state.points == 0 ? "" : String(state.points)
    if text != points { text = points }
  }
  
  private func choose(_ points: Int)
  {
    isTyping = false
    state.points = points
  }
  
  private func stepButton(_ icon: ImageResource, label: LocalizedStringResource, isEnabled: Bool, action: @escaping () -> Void) -> some View
  {
    Button(action: action)
    {
      Image(icon)
        .iconSize(23)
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
        .style(Styles.message.color(isOn ? Colors.beis : Colors.darkGreen))
        .padding(.horizontal, 16)
        .frame(height: 38)
        .sketchCard(fill: isOn ? Colors.darkGreen : .white, lineWidth: 1.4, radius: 19, seed: UInt64(title.key.count), offset: isOn ? 0 : 2)
        .contentShape(.capsule)
    }
    .buttonStyle(.plain)
  }
}


// MARK: - Preview
#Preview { PreviewBox { PointsPicker(state: PreviewData.donatePoints, balance: 40) } }

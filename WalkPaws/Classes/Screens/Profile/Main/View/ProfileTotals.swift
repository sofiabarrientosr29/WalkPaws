import SwiftUI

struct ProfileTotals: View
{
  @ObservedObject var state: ProfileState
  
  var body: some View
  {
    HStack(spacing: 0)
    {
      total((Double(state.meters) / 1000).formatted(.number.precision(.fractionLength(1)).locale(LanguageManager.shared.locale)), .kilometres)
      separator
      total(state.duration.durationText, .time)
    }
    .padding(.vertical, 14)
    .background(Colors.darkGreen, in: SketchShape(radius: 20, seed: 12, wobble: 1.6))
  }
  
  private var separator: some View
  {
    DashedLine()
      .stroke(Colors.beis.opacity(0.6), style: StrokeStyle(lineWidth: 1.5, dash: [5, 5]))
      .frame(width: 1, height: 52)
  }
  
  private func total(_ value: String, _ title: LocalizedStringResource) -> some View
  {
    VStack(spacing: 0)
    {
      Text(value).style(Styles.number.color(Colors.beis)).lineLimit(1).minimumScaleFactor(0.6)
      Text(title).style(Styles.text5.color(Colors.beis)).opacity(0.85)
    }
    .foregroundStyle(Colors.beis)
    .padding(.horizontal, 4)
    .frame(maxWidth: .infinity)
    .accessibilityElement(children: .combine)
  }
}


// MARK: - Preview
#Preview { PreviewBox { ProfileTotals(state: PreviewData.ownProfile) } }

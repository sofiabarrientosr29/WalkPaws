import SwiftUI

struct ProfileTotals: View
{
    @ObservedObject var state: ProfileState
    
    var body: some View
    {
        HStack(spacing: 0)
        {
            total(state.walks.count.formatted(.number.locale(LanguageManager.shared.locale)), state.walks.count == 1 ? .walk : .walks)
            separator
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
            Text(value).font(Fonts.hand(24)).lineLimit(1).minimumScaleFactor(0.6)
            Text(title).font(Fonts.Manrope.medium(12)).opacity(0.85)
        }
        .foregroundStyle(Colors.beis)
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

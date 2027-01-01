import SwiftUI

struct AgendaSummary: View
{
  @ObservedObject var state: ShelterAgendaState
  
  var body: some View
  {
    let walks = state.shownDays.flatMap(state.walks).filter { $0.status == .completed }
    let km = Double(walks.reduce(0) { $0 + $1.distance }) / 1000
    
    return HStack(spacing: 0)
    {
      StatValue(value: walks.count.formatted(.number.locale(LanguageManager.shared.locale)), title: .walksDone)
      StatValue(value: km.formatted(.number.precision(.fractionLength(1)).locale(LanguageManager.shared.locale)), title: .kilometres)
      StatValue(value: walks.reduce(0) { $0 + $1.duration }.durationText, title: .time)
    }
    .padding(.vertical, 12)
    .padding(.horizontal, 10)
    .sketchCard(fill: Colors.leaf, seed: 44)
  }
}


// MARK: - Preview
#Preview { PreviewBox { AgendaSummary(state: PreviewData.agenda) } }

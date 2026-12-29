import SwiftUI

struct AgendaShortcuts: View
{
    @ObservedObject var state: ShelterAgendaState
    let onDay: (Date, Bool) -> Void
    
    var body: some View
    {
        ScrollView(.horizontal, showsIndicators: false)
        {
            HStack(spacing: 10)
            {
                shortcut(.today, daysAgo: 0, week: false)
                shortcut(.yesterday, daysAgo: 1, week: false)
                shortcut(.thisWeek, daysAgo: 0, week: true)
                shortcut(.pastWeek, daysAgo: 7, week: true)
            }
            .padding(.vertical, 2)
        }
        .scrollClipDisabled()
    }
    
    @ViewBuilder
    private func shortcut(_ title: LocalizedStringResource, daysAgo: Int, week: Bool) -> some View
    {
        if let date = state.calendar.date(byAdding: .day, value: -daysAgo, to: state.today)
        {
            let isOn = state.showsWeek == week && state.calendar.isDate(date, equalTo: state.day, toGranularity: week ? .weekOfYear : .day)
            
            Button { onDay(date, week) } label: { SketchChip(title: title, isOn: isOn) }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? .isSelected : [])
        }
    }
}

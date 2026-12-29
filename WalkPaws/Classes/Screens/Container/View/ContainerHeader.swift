import SwiftUI

struct ContainerHeader: View
{
    let isShelter: Bool
    let showsLine: Bool
    let onCalendar: () -> Void
    let onNotices: () -> Void
    
    var body: some View
    {
        HStack(spacing: 8)
        {
            DogLogo().frame(width: 46).padding(.vertical, 5)
            
            Text(verbatim: "WalkPaws")
                .font(Fonts.hand(21))
                .foregroundStyle(Colors.darkGreen)
            
            Spacer()
            
            HStack(spacing: 2)
            {
                calendarButton
                NoticeBell(action: onNotices)
            }
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 6)
        .overlay(alignment: .bottom)
        {
            Colors.leaf
                .frame(height: 1)
                .opacity(showsLine ? 1 : 0)
        }
    }
    
    /// El paseador abre su calendario; el refugio, su agenda de paseos.
    private var calendarButton: some View
    {
        Button(action: onCalendar)
        {
            Image(systemName: "calendar")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Colors.darkGreen)
                .frame(width: 44, height: 44)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isShelter ? .walkPlanner : .calendar)
    }
}

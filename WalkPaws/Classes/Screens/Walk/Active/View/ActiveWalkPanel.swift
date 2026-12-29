import MapKit
import SwiftUI

struct ActiveWalkPanel: View
{
    @ObservedObject var state: ActiveWalkState
    let onFinish: () -> Void
    let onCancel: () -> Void
    
    var body: some View
    {
        let isNear = state.manager.isNear(state.walk.shelter)
        
        return VStack(spacing: 14)
        {
            Text(.onWalkWith(state.walk.dog.name))
                .style(Styles.section)
                .accessibilityAddTraits(.isHeader)
            
            HStack(spacing: 0)
            {
                counter(.time) { Text(state.walk.startedAt, style: .timer) }
                separator
                counter(.kilometres) { Text(state.manager.meters / 1000, format: .number.precision(.fractionLength(2))) }
                separator
                counter(.pointsTitle) { Text(Walk.points(meters: state.manager.meters), format: .number) }
            }
            .padding(.vertical, 12)
            .background(Colors.darkGreen, in: SketchShape(radius: 20, seed: 12, wobble: 1.6))
            
            if state.manager.isDenied
            {
                LocationNotice(message: .locationToCount)
            }
            else if !isNear
            {
                Text(state.manager.distance(to: state.walk.shelter).map { .distanceToFinish(state.walk.shelter.name, $0.distanceText) } ?? .findingYourLocation)
                    .style(Styles.message)
                    .multilineTextAlignment(.center)
            }
            
            PrimaryButton(title: .finishWalk, isLoading: state.manager.isBusy, action: onFinish)
                .disabled(!isNear)
                .opacity(isNear ? 1 : 0.45)
            
            Button(.cancelWalk, action: onCancel)
                .font(Fonts.Manrope.bold(14))
                .foregroundStyle(Colors.gray)
                .underline()
                .disabled(state.manager.isBusy)
        }
        .padding(20)
        .background
        {
            UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28)
                .fill(Colors.beis)
                .shadow(color: Colors.darkGreen.opacity(0.18), radius: 10, y: -2)
        }
    }
    
    private var separator: some View
    {
        DashedLine()
            .stroke(Colors.beis.opacity(0.6), style: StrokeStyle(lineWidth: 1.5, dash: [5, 5]))
            .frame(width: 1, height: 52)
    }
    
    private func counter(_ title: LocalizedStringResource, @ViewBuilder value: () -> some View) -> some View
    {
        VStack(spacing: 0)
        {
            value()
                .font(Fonts.hand(26))
                .monospacedDigit()
                .multilineTextAlignment(.center)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            
            Text(title).font(Fonts.Manrope.medium(12)).opacity(0.85)
        }
        .foregroundStyle(Colors.beis)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

import SwiftUI

struct DogFacts: View
{
    @ObservedObject var state: DogDetailState
    
    var body: some View
    {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible())], spacing: 12)
        {
            if let age = state.dog.ageText { fact(.age, tr(age), icon: .icnHourglass) }
            if let birthday = state.dog.birthdayText { fact(.birthday, birthday, icon: .icnCake) }
            fact(.size, tr(state.dog.sizeText), icon: .icnRuler)
            fact(.energy, tr(state.dog.energyText), icon: .icnBolt)
            fact(.walks, state.dog.walksCount.formatted(.number.locale(LanguageManager.shared.locale)), icon: .icnPaw)
            fact(.lastWalk, state.dog.lastWalkAt.map { $0.formatted(.dateTime.day().month().locale(LanguageManager.shared.locale)) } ?? tr(.noneYet), icon: .icnClock)
        }
    }
    
    private func fact(_ title: LocalizedStringResource, _ value: String, icon: ImageResource) -> some View
    {
        HStack(spacing: 10)
        {
            Image(icon)
                .iconSize(22)
                .foregroundStyle(Colors.orange)
                .frame(width: 24)
                .accessibilityHidden(true)
            
            VStack(alignment: .leading, spacing: 1)
            {
                Text(title).font(Fonts.Manrope.medium(12)).foregroundStyle(Colors.gray)
                Text(value).style(Styles.button)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            
            Spacer(minLength: 0)
        }
        .padding(12)
        .sketchCard(lineWidth: 1.4, seed: UInt64(title.key.count + 50), offset: 2)
        .accessibilityElement(children: .combine)
    }
}

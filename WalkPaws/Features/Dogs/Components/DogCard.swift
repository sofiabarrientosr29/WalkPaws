import SwiftUI

struct DogCard: View
{
    let dog: Dog
    
    var body: some View
    {
        VStack(alignment: .leading, spacing: 3)
        {
            DogPhoto(dog: dog)
                .frame(height: 116)
                .clipShape(SketchShape(radius: 14, seed: 5))
                .overlay(alignment: .bottomLeading)
                {
                    if !dog.canWalk { DogStatusLabel(dog: dog).padding(8) }
                }
                .opacity(dog.canWalk ? 1 : 0.75)
                .overlay(alignment: .topTrailing)
                {
                    if let cost = dog.operation_cost, let left = dog.operationLeft, left > 0
                    {
                        Label((Double(cost - left) / Double(cost)).formatted(.percent.precision(.fractionLength(0)).locale(AppLanguage.shared.locale)), systemImage: "cross.case.fill")
                            .font(Fonts.Manrope.bold(12))
                            .foregroundStyle(Colors.beis)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .background(Colors.orange, in: .capsule)
                            .padding(8)
                    }
                }
                .padding(.bottom, 4)
            
            HStack(alignment: .firstTextBaseline)
            {
                Text(dog.name).font(Fonts.hand(18))
                Spacer(minLength: 4)
                if let age = dog.ageText { Text(age).font(Fonts.Manrope.bold(12)) }
            }
            .foregroundStyle(Colors.darkGreen)
            
            Text(dog.breed)
                .font(Fonts.Manrope.medium(13))
                .foregroundStyle(Colors.gray)
            
            if let shelter = dog.shelter
            {
                HStack(spacing: 3)
                {
                    Image("icn_location").resizable().scaledToFit().frame(width: 13, height: 13).accessibilityHidden(true)
                    Text(shelter.name).font(Fonts.Manrope.medium(12)).foregroundStyle(Colors.green)
                }
            }
        }
        .lineLimit(1)
        .padding(10)
        .sketchCard(seed: UInt64(dog.name.unicodeScalars.reduce(0) { $0 + Int($1.value) }))
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}

struct DogStatusLabel: View
{
    let dog: Dog
    
    var body: some View
    {
        Text(dog.statusText)
            .font(Fonts.Manrope.bold(12))
            .foregroundStyle(Colors.darkGreen)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(dog.canWalk ? Colors.leaf : Colors.yellow, in: .capsule)
    }
}

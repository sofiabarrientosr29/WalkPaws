import SwiftUI

struct ManagedDogInfo: View
{
    let dog: Dog
    
    var body: some View
    {
        let facts = [dog.ageText.map(tr), tr(dog.sexText), tr(dog.sizeText), tr(.energyValue(tr(dog.energyText))), tr(dog.status.title)] + dog.personality
        
        return DetailSection(title: .theirDetails)
        {
            FlowLayout
            {
                ForEach(facts.compactMap(\.self), id: \.self)
                {
                    Text($0)
                        .style(Styles.tag)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Colors.superLightGreen, in: .capsule)
                }
            }
            
            ForEach([dog.statusNote, dog.description, dog.walkTips].compactMap(\.self).filter { !$0.isEmpty }, id: \.self)
            {
                Text($0).style(Styles.text2)
            }
        }
    }
}

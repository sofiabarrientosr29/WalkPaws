import SwiftUI

struct DogRow: View
{
    let dogs: [Dog]
    let onDog: (Dog) -> Void
    
    var body: some View
    {
        ScrollView(.horizontal, showsIndicators: false)
        {
            HStack(spacing: 14)
            {
                ForEach(dogs)
                {
                    dog in
                    Button { onDog(dog) } label: { DogCard(dog: dog).frame(width: 172) }
                        .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 5)
        }
    }
}

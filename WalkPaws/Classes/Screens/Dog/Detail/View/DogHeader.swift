import SwiftUI

struct DogHeader: View
{
  @ObservedObject var state: DogDetailState
  
  var body: some View
  {
    HStack(alignment: .top)
    {
      VStack(alignment: .leading, spacing: 4)
      {
        Text(state.dog.name)
          .style(Styles.title1)
          .accessibilityAddTraits(.isHeader)
        
        Text(verbatim: "\(state.dog.breed) · \(tr(state.dog.sexText))")
          .style(Styles.text2)
        
        HStack(spacing: 3)
        {
          Image(.icnLocation).resizable().scaledToFit().frame(width: 15, height: 15).accessibilityHidden(true)
          Text(state.shelter.name).style(Styles.detail2)
        }
      }
      
      Spacer(minLength: 8)
      
      VStack(alignment: .trailing, spacing: 8)
      {
        DogStatusLabel(dog: state.dog)
        
        if let rating = state.rating
        {
          HStack(spacing: 4)
          {
            Image(.icnStar).resizable().scaledToFit().frame(width: 15, height: 15).accessibilityHidden(true)
            Text(rating, format: .number.precision(.fractionLength(1))).style(Styles.button)
          }
          .foregroundStyle(Colors.darkGreen)
        }
      }
      .padding(.top, 8)
    }
  }
}


// MARK: - Preview
#Preview { PreviewBox { DogHeader(state: PreviewData.dogDetail) } }

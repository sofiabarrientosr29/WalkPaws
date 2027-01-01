import SwiftUI

/// Una donación o un donante: su foto, su nombre y los puntos a la derecha.
struct DonationHistoryRow<Photo: View>: View
{
  let title: String
  let detail: String
  let amount: String
  /// Puesto entre los que más han donado.
  var position: Int?
  @ViewBuilder let photo: Photo
  
  var body: some View
  {
    HStack(spacing: 12)
    {
      if let position
      {
        Text(position, format: .number)
          .style(Styles.card)
          .frame(width: 34, height: 34)
          .background(position <= 3 ? Colors.yellow : Colors.superLightGreen, in: SketchShape(radius: 17, seed: 7))
      }
      
      photo
      
      VStack(alignment: .leading, spacing: 0)
      {
        Text(title).style(Styles.cellTitleSmall)
        Text(detail).style(Styles.date)
      }
      .lineLimit(1)
      .minimumScaleFactor(0.75)
      
      Spacer(minLength: 0)
      Text(amount).style(Styles.cellTitleSmall).lineLimit(1).fixedSize()
    }
    .padding(12)
    .sketchCard(lineWidth: 1.4, seed: UInt64(title.count + 14), offset: 2)
    .contentShape(.rect)
    .accessibilityElement(children: .combine)
  }
}


// MARK: - Preview
#Preview
{
  PreviewBox
  {
    DonationHistoryRow(title: PreviewData.person.name, detail: PreviewData.dog.name, amount: "+5", position: 1) { UserAvatar(name: PreviewData.person.name, url: nil) }
  }
}

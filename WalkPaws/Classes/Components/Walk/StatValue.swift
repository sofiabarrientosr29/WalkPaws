import SwiftUI

/// Un número con su nombre debajo.
struct StatValue: View
{
  let value: String
  let title: LocalizedStringResource
  
  var body: some View
  {
    VStack(spacing: 2)
    {
      Text(value).style(Styles.section).contentTransition(.numericText())
      Text(title).style(Styles.text5)
    }
    .lineLimit(1)
    .minimumScaleFactor(0.7)
    .padding(.horizontal, 4)
    .frame(maxWidth: .infinity)
    .accessibilityElement(children: .combine)
  }
}


// MARK: - Preview
#Preview { PreviewBox { StatValue(value: "2,4 km", title: .today) } }

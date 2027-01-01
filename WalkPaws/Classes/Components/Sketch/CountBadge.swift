import SwiftUI

/// Número de cosas sin leer.
struct CountBadge: View
{
  let count: Int
  
  var body: some View
  {
    Text(verbatim: count > 9 ? "9+" : "\(count)")
      .style(Styles.tag.size(11))
      .padding(.horizontal, 5)
      .frame(minWidth: 19, minHeight: 19)
      .background(Colors.yellow, in: .capsule)
      .overlay { Capsule().stroke(Colors.darkGreen, lineWidth: 1.4) }
  }
}


// MARK: - Preview
#Preview { PreviewBox { CountBadge(count: 3) } }

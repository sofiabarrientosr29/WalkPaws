import SwiftUI

/// Foto redonda de otra persona, o la inicial de su nombre si no tiene.
struct UserAvatar: View
{
  let name: String
  let url: URL?
  var size: CGFloat = 46
  
  var body: some View
  {
    // Un color fijo para cada persona, según su nombre.
    let colors = [Colors.softOrange, Colors.softYellow, Colors.leaf]
    let index = name.unicodeScalars.reduce(0) { $0 + Int($1.value) } % colors.count
    
    colors[index]
      .overlay
      {
        AsyncImage(url: url) { $0.resizable().scaledToFill() }
          placeholder:
          {
            Text(name.prefix(1).uppercased())
              .style(Styles.title1.size(size * 0.43))
          }
      }
      .frame(width: size, height: size)
      .clipShape(SketchShape(radius: size / 2, seed: 7))
      .overlay { SketchShape(radius: size / 2, seed: 7).stroke(Colors.darkGreen, lineWidth: 1.8) }
      .accessibilityHidden(true)
  }
}


// MARK: - Preview
#Preview
{
  PreviewBox
  {
    UserAvatar(name: PreviewData.person.name, url: nil)
    UserAvatar(name: PreviewData.person.name, url: PreviewData.avatarURL, size: 92)
  }
}

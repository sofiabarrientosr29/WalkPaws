import SwiftUI

struct ShelterActions: View
{
  @ObservedObject var state: ShelterDetailState
  
  var body: some View
  {
    HStack(spacing: 14)
    {
      if let url = state.shelter.directionsURL { link(.directions, icon: .icnMap, url: url, fill: Colors.leaf) }
      if let url = state.shelter.phoneURL { link(.call, icon: .icnCall, url: url, fill: Colors.softOrange) }
    }
  }
  
  private func link(_ title: LocalizedStringResource, icon: ImageResource, url: URL, fill: Color) -> some View
  {
    Link(destination: url)
    {
      Label(title, image: icon)
        .style(Styles.button)
        .frame(maxWidth: .infinity)
        .frame(height: 48)
        .sketchCard(fill: fill, seed: UInt64(title.key.count))
    }
  }
}


// MARK: - Preview
#Preview { PreviewBox { ShelterActions(state: PreviewData.shelterDetail) } }

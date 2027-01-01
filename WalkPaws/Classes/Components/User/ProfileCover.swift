import SwiftUI

/// Cabecera de los perfiles: portada a todo el ancho, una hoja redondeada encima y la foto entre las dos.
struct ProfileCover<Cover: View, Photo: View, Content: View>: View
{
  var height: CGFloat = 190
  @ViewBuilder let cover: Cover
  @ViewBuilder let photo: Photo
  @ViewBuilder let content: Content
  
  var body: some View
  {
    VStack(spacing: 0)
    {
      Color.clear
        .frame(height: height)
        .overlay { cover }
        .clipped()
        .contentShape(.rect)
      
      VStack(spacing: 0) { content }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 20)
        .padding(.top, Constants.profilePhotoSize / 2 + 12)
        .background(Colors.beis, in: UnevenRoundedRectangle(topLeadingRadius: 34, topTrailingRadius: 34))
        .overlay(alignment: .top) { photo.padding(6).background(Colors.beis, in: .circle).offset(y: -Constants.profilePhotoSize / 2 - 6) }
        .padding(.top, -34)
    }
  }
}

/// Bolita con un lápiz, pegada a la derecha de la foto de la cuenta propia.
struct ProfileEditButton: View
{
  let action: () -> Void
  
  var body: some View
  {
    Button(action: action)
    {
      Image(.icnPencil)
        .iconSize(19)
        .foregroundStyle(Colors.darkGreen)
        .frame(width: 40, height: 40)
        .sketchCard(fill: Colors.yellow, radius: 20, seed: 7, offset: 0)
        .contentShape(.circle)
    }
    .buttonStyle(.plain)
    .accessibilityLabel(.editProfile)
    .offset(x: 16, y: 26)
  }
}

/// Nombre y ciudad, debajo de la foto.
struct ProfileName: View
{
  let name: String
  let place: String?
  
  var body: some View
  {
    VStack(spacing: 4)
    {
      Text(name).style(Styles.title3).accessibilityAddTraits(.isHeader)
      
      if let place
      {
        HStack(spacing: 4)
        {
          Image(.icnPin).iconSize(16).foregroundStyle(Colors.gray).accessibilityHidden(true)
          Text(place).style(Styles.detail2)
        }
      }
    }
    .multilineTextAlignment(.center)
  }
}

/// Botón redondeado de los perfiles. El principal va relleno.
struct ProfileButton: View
{
  let title: LocalizedStringResource
  var icon: ImageResource?
  var isFilled = false
  var isLoading = false
  let action: () -> Void
  
  var body: some View
  {
    Button(action: action)
    {
      HStack(spacing: 8)
      {
        if let icon { Image(icon).iconSize(19) }
        Text(title).style(Styles.button.color(isFilled ? Colors.beis : Colors.darkGreen)).lineLimit(1).minimumScaleFactor(0.8)
      }
      .foregroundStyle(isFilled ? Colors.beis : Colors.darkGreen)
      .padding(.horizontal, 10)
      .frame(maxWidth: .infinity)
      .frame(height: 48)
      .sketchCard(fill: isFilled ? Colors.darkGreen : .white, radius: 24, seed: UInt64(title.key.count + 4), offset: 0)
      .contentShape(.capsule)
    }
    .buttonStyle(.plain)
    .disabled(isLoading)
    .opacity(isLoading ? 0.5 : 1)
  }
}


// MARK: - Preview
#Preview
{
  PreviewBox
  {
    ProfileCover
    {
      ShelterPhoto(url: nil)
    }
    photo:
    {
      UserAvatar(name: PreviewData.person.name, url: PreviewData.avatarURL, size: 104).overlay(alignment: .trailing) { ProfileEditButton {} }
    }
    content:
    {
      ProfileName(name: PreviewData.person.name, place: PreviewData.person.city)
      ProfileButton(title: .messages, isFilled: true) {}
    }
  }
}

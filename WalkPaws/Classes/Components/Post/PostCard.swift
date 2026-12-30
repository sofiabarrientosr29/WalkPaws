import SwiftUI

/// Resumen de una publicación, para que quepan casi dos por pantalla. El texto entero y el mapa están al abrirla.
struct PostCard: View
{
    let post: Post
    let author: Author?
    let avatarURL: URL?
    let photoURLs: [URL]
    let isMine: Bool
    let isLiked: Bool
    let onOpen: () -> Void
    let onLike: () -> Void
    let onDelete: () -> Void
    let onAuthor: (() -> Void)?
    let onDog: (Dog, Shelter) -> Void
    let onShelter: (Shelter) -> Void
    
    var body: some View
    {
        VStack(alignment: .leading, spacing: 10)
        {
            header
            if !photoURLs.isEmpty { PhotoCarousel(urls: photoURLs, height: 170, isCompact: true) }
            
            VStack(alignment: .leading, spacing: 2)
            {
                Text(post.title)
                    .font(Fonts.hand(19))
                    .foregroundStyle(Colors.darkGreen)
                    .lineLimit(1)
                    .accessibilityAddTraits(.isHeader)
                
                if let description = post.description, !description.isEmpty
                {
                    Text(description).style(Styles.text2).lineLimit(2)
                }
            }
            
            if post.distance != nil { places }
            
            HStack(spacing: 8)
            {
                PostActions(likes: post.likesCount, comments: post.commentsCount, isLiked: isLiked, onLike: onLike, onComment: onOpen)
                if let meters = post.distance { WalkFacts(meters: meters, duration: TimeInterval(post.duration ?? 0), isCompact: true) }
            }
            .padding(.vertical, -6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .sketchCard(fill: author?.isShelter == true ? Colors.leaf : .white, seed: UInt64(post.title.count + 40))
        .contentShape(.rect)
        .onTapGesture(perform: onOpen)
        .accessibilityAction(named: .viewPost, onOpen)
    }
    
    /// El perro y el refugio del paseo.
    private var places: some View
    {
        HStack(spacing: 8)
        {
            if let dog = post.dog
            {
                place(dog.name, label: .dog, color: Colors.yellow, action: { if let shelter = post.shelter { onDog(dog, shelter) } }) { DogPhoto(dog: dog, drawingPadding: 3) }
            }
            
            if let shelter = post.shelter
            {
                place(shelter.name, label: .shelter, color: author?.isShelter == true ? .white : Colors.leaf, action: { onShelter(shelter) }) { ShelterPhoto(url: shelter.profileImageUrl) }
            }
        }
    }
    
    private func place(_ name: String, label: LocalizedStringResource, color: Color, action: @escaping () -> Void, @ViewBuilder photo: () -> some View) -> some View
    {
        Button(action: action)
        {
            HStack(spacing: 6)
            {
                photo().frame(width: 28, height: 28).clipShape(.circle)
                Text(name).font(Fonts.hand(14)).foregroundStyle(Colors.darkGreen).lineLimit(1)
            }
            .padding(.leading, 4)
            .padding(.trailing, 12)
            .frame(height: 36)
            .background(color, in: .capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .accessibilityElement()
        .accessibilityLabel("\(label): \(name)")
        .accessibilityAddTraits(.isButton)
    }
    
    private var header: some View
    {
        HStack(spacing: 10)
        {
            PostAuthor(author: author, avatarURL: avatarURL, date: post.createdAt, size: 40, action: onAuthor)
            Spacer(minLength: 0)
            
            if isMine
            {
                Button(action: onDelete)
                {
                    Image(.icnTrash)
                        .iconSize(21)
                        .foregroundStyle(Colors.gray)
                        .frame(width: 40, height: 40)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(.deletePost)
            }
        }
    }
}

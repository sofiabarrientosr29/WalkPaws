import SwiftUI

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
        VStack(alignment: .leading, spacing: 14)
        {
            header
            if !photoURLs.isEmpty { PhotoCarousel(urls: photoURLs, height: 290) }
            
            VStack(alignment: .leading, spacing: 4)
            {
                Text(post.title)
                    .font(Fonts.hand(21))
                    .foregroundStyle(Colors.darkGreen)
                    .accessibilityAddTraits(.isHeader)
                
                if let description = post.description, !description.isEmpty
                {
                    Text(description).font(Fonts.Manrope.medium(15)).foregroundStyle(Colors.green).lineLimit(4)
                }
            }
            
            if let meters = post.distance_m
            {
                WalkHighlight(
                    dog: post.dog,
                    shelter: post.shelter,
                    meters: meters,
                    duration: TimeInterval(post.duration_s ?? 0),
                    route: post.route ?? [],
                    onDog: { if let dog = post.dog, let shelter = post.shelter { onDog(dog, shelter) } },
                    onShelter: { if let shelter = post.shelter { onShelter(shelter) } }
                )
            }
            
            PostActions(likes: post.likesCount, comments: post.commentsCount, isLiked: isLiked, onLike: onLike, onComment: onOpen)
                .padding(.vertical, -6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .sketchCard(fill: author?.isShelter == true ? Colors.leaf : .white, seed: UInt64(post.title.count + 40))
        .contentShape(.rect)
        .onTapGesture(perform: onOpen)
        .accessibilityAction(named: "Ver publicación", onOpen)
    }
    
    private var header: some View
    {
        HStack(spacing: 10)
        {
            PostAuthor(author: author, avatarURL: avatarURL, date: post.created_at, action: onAuthor)
            Spacer(minLength: 0)
            
            if isMine
            {
                Button(action: onDelete)
                {
                    Image(systemName: "trash")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Colors.gray)
                        .frame(width: 40, height: 40)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Eliminar publicación")
            }
        }
    }
}

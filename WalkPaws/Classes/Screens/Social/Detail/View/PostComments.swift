import SwiftUI

/// Comentarios de una publicación. Los borra quien los escribe o el autor de la publicación.
struct PostComments: View
{
    let post: Post
    let social: SocialState
    let comments: [PostComment]?
    let hasError: Bool
    let onDelete: (PostComment) -> Void
    let onAuthor: (Author) -> Void
    
    var body: some View
    {
        DetailSection(title: .comments)
        {
            if hasError { message(.commentsCouldntBeLoaded) }
            else if let comments
            {
                if comments.isEmpty { message(.writeTheFirstComment) }
                ForEach(comments) { row($0) }
            }
            else { ProgressView().tint(Colors.darkGreen).frame(maxWidth: .infinity) }
        }
    }
    
    private func message(_ text: LocalizedStringResource) -> some View
    {
        Text(text).style(Styles.detail1)
    }
    
    private func row(_ comment: PostComment) -> some View
    {
        let author = social.authors[comment.userId]
        let canDelete = [comment.userId, post.userId].contains(social.currentUserId)
        
        return VStack(alignment: .leading, spacing: 8)
        {
            HStack(spacing: 0)
            {
                PostAuthor(author: author, avatarURL: social.avatarURL(of: author), date: comment.createdAt, size: 36) { if let author { onAuthor(author) } }
                Spacer(minLength: 0)
                
                if canDelete
                {
                    Button { onDelete(comment) } label:
                    {
                        Image(.icnTrash)
                            .iconSize(18)
                            .foregroundStyle(Colors.gray)
                            .frame(width: 40, height: 40)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(.deleteComment)
                }
            }
            
            Text(comment.body).style(Styles.body1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .sketchCard(fill: author?.isShelter == true ? Colors.leaf : .white, lineWidth: 1.4, seed: UInt64(comment.body.count), offset: 2)
    }
}

/// Barra de abajo para escribir un comentario o un mensaje.
struct CommentBar: View
{
    let isSending: Bool
    @Binding var text: String
    var placeholder: LocalizedStringResource = .writeAComment
    var sendLabel: LocalizedStringResource = .sendComment
    var limit = 500
    /// Botón a la izquierda del campo.
    var leading: AnyView?
    let onSend: () -> Void
    
    private var isEmpty: Bool { text.trimmed.isEmpty }
    
    var body: some View
    {
        HStack(alignment: .bottom, spacing: 10)
        {
            leading
            
            TextField(placeholder, text: $text, prompt: Text(placeholder).foregroundStyle(Colors.lightGreyGreen), axis: .vertical)
                .lineLimit(1...4)
                .style(Styles.body1)
                .tint(Colors.orange)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .sketchCard(lineWidth: 1.4, seed: 23, offset: 0)
                .onChange(of: text) { if text.count > limit { text = String(text.prefix(limit)) } }
            
            Button(action: onSend)
            {
                Group
                {
                    if isSending { ProgressView().tint(Colors.beis) }
                    else { Image(.icnSend).iconSize(22).foregroundStyle(Colors.beis) }
                }
                .frame(width: 46, height: 46)
                .background(Colors.orange, in: SketchShape(radius: 23, seed: 3))
            }
            .buttonStyle(.plain)
            .disabled(isEmpty || isSending)
            .opacity(isEmpty ? 0.5 : 1)
            .accessibilityLabel(sendLabel)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background { Colors.beis.ignoresSafeArea(edges: .bottom) }
        .overlay(alignment: .top) { Colors.leaf.frame(height: 1) }
    }
}

import SwiftUI

/// Comentarios de una publicación. Los borra quien los escribe o el autor de la publicación.
struct PostComments: View
{
    let post: Post
    let viewModel: SocialViewModel
    let comments: [PostComment]?
    let hasError: Bool
    let onDelete: (PostComment) -> Void
    
    @Environment(Router.self) private var router
    
    var body: some View
    {
        DetailSection(title: tr("Comentarios"))
        {
            if hasError { message(tr("No se pudieron cargar los comentarios.")) }
            else if let comments
            {
                if comments.isEmpty { message(tr("Escribe el primer comentario.")) }
                ForEach(comments) { row($0) }
            }
            else { ProgressView().tint(Colors.darkGreen).frame(maxWidth: .infinity) }
        }
    }
    
    private func message(_ text: String) -> some View
    {
        Text(text).font(Fonts.Manrope.medium(15)).foregroundStyle(Colors.gray)
    }
    
    private func row(_ comment: PostComment) -> some View
    {
        let author = viewModel.authors[comment.user_id]
        let canDelete = [comment.user_id, post.user_id].contains(viewModel.currentUserId)
        
        return VStack(alignment: .leading, spacing: 8)
        {
            HStack(spacing: 0)
            {
                PostAuthor(author: author, avatarURL: viewModel.avatarURL(of: author), date: comment.created_at, size: 36) { if let author { router.open(author) } }
                Spacer(minLength: 0)
                
                if canDelete
                {
                    Button { onDelete(comment) } label:
                    {
                        Image(systemName: "trash")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Colors.gray)
                            .frame(width: 40, height: 40)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Eliminar comentario")
                }
            }
            
            Text(comment.body).font(Fonts.Manrope.medium(15)).foregroundStyle(Colors.darkGreen)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .sketchCard(fill: author?.isShelter == true ? Colors.leaf : .white, lineWidth: 1.4, seed: UInt64(comment.body.count), offset: 2)
    }
}

/// Barra de abajo para escribir un comentario.
struct CommentBar: View
{
    let isSending: Bool
    @Binding var text: String
    let onSend: () -> Void
    
    private var isEmpty: Bool { text.trimmed.isEmpty }
    
    var body: some View
    {
        HStack(alignment: .bottom, spacing: 10)
        {
            TextField("Escribe un comentario", text: $text, prompt: Text("Escribe un comentario").foregroundStyle(Colors.lightGreyGreen), axis: .vertical)
                .lineLimit(1...4)
                .font(Fonts.Manrope.medium(15))
                .foregroundStyle(Colors.darkGreen)
                .tint(Colors.orange)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .sketchCard(lineWidth: 1.4, seed: 23, offset: 0)
                .onChange(of: text) { if text.count > 500 { text = String(text.prefix(500)) } }
            
            Button(action: onSend)
            {
                Group
                {
                    if isSending { ProgressView().tint(Colors.beis) }
                    else { Image(systemName: "paperplane.fill").font(.system(size: 17, weight: .bold)).foregroundStyle(Colors.beis) }
                }
                .frame(width: 46, height: 46)
                .background(Colors.orange, in: SketchShape(radius: 23, seed: 3))
            }
            .buttonStyle(.plain)
            .disabled(isEmpty || isSending)
            .opacity(isEmpty ? 0.5 : 1)
            .accessibilityLabel("Enviar comentario")
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background { Colors.beis.ignoresSafeArea(edges: .bottom) }
        .overlay(alignment: .top) { Colors.leaf.frame(height: 1) }
    }
}

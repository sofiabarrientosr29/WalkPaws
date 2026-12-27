import SwiftUI

/// Escribir, editar o borrar la reseña propia.
struct ReviewEditorView: View
{
    let subject: ReviewRequest.Subject
    let name: String
    let review: Review?
    var onChange: () async -> Void = {}
    
    @State private var rating: Int
    @State private var comment: String
    @State private var isSaving = false
    @State private var isConfirmingDelete = false
    @State private var alert: AppAlert?
    
    @Environment(\.dismiss) private var dismiss
    
    private let maxLength = 500
    
    init(subject: ReviewRequest.Subject, name: String, review: Review?, onChange: @escaping () async -> Void = {})
    {
        self.subject = subject
        self.name = name
        self.review = review
        self.onChange = onChange
        _rating = State(initialValue: review?.rating ?? 0)
        _comment = State(initialValue: review?.comment ?? "")
    }
    
    var body: some View
    {
        ScrollView
        {
            VStack(spacing: 18)
            {
                VStack(spacing: 4)
                {
                    Text(review == nil ? "¿Qué tal ha ido?" : "Tu reseña")
                        .font(Fonts.hand(26))
                        .foregroundStyle(Colors.darkGreen)
                        .accessibilityAddTraits(.isHeader)
                    
                    Text(name)
                        .font(Fonts.Manrope.medium(15))
                        .foregroundStyle(Colors.gray)
                }
                
                stars
                commentField
                
                PrimaryButton(title: "Publicar", isLoading: isSaving, action: save)
                    .opacity(rating == 0 ? 0.5 : 1)
                    .disabled(rating == 0)
                
                if review != nil
                {
                    Button("Borrar reseña") { isConfirmingDelete = true }
                        .font(Fonts.Manrope.bold(15))
                        .foregroundStyle(Colors.gray)
                        .underline()
                        .disabled(isSaving)
                }
            }
            .padding(24)
            .padding(.top, 10)
        }
        .background(Colors.beis)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled(isSaving)
        .appAlert($alert)
        .confirmationDialog("¿Borrar tu reseña?", isPresented: $isConfirmingDelete, titleVisibility: .visible)
        {
            Button("Borrar", role: .destructive, action: delete)
        }
    }
    
    private var stars: some View
    {
        HStack(spacing: 8)
        {
            ForEach(1...5, id: \.self)
            {
                value in
                Button { rating = value } label:
                {
                    Image(systemName: value <= rating ? "star.fill" : "star")
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundStyle(value <= rating ? Colors.orange : Colors.lightGreenFooter)
                        .frame(width: 46, height: 46)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(value == 1 ? "1 estrella" : "\(value) estrellas")
                .accessibilityAddTraits(value == rating ? .isSelected : [])
            }
        }
    }
    
    private var commentField: some View
    {
        TextField(
            "Comentario",
            text: $comment,
            prompt: Text("Cuéntanos tu experiencia (opcional)").foregroundStyle(Colors.lightGreyGreen),
            axis: .vertical
        )
        .lineLimit(4...8)
        .font(Fonts.Manrope.medium(15))
        .foregroundStyle(Colors.darkGreen)
        .tint(Colors.orange)
        .padding(16)
        .sketchCard(seed: 23)
        .onChange(of: comment)
        {
            if comment.count > maxLength { comment = String(comment.prefix(maxLength)) }
        }
    }
    
    // MARK: - Requests
    private func save()
    {
        let text = comment.trimmed
        perform { try await ReviewRequest.shared.saveReview(subject, rating: rating, comment: text.isEmpty ? nil : text) }
    }
    
    private func delete()
    {
        perform { try await ReviewRequest.shared.deleteReview(subject) }
    }
    
    private func perform(_ request: @escaping () async throws -> Void)
    {
        isSaving = true
        
        Task
        {
            defer { isSaving = false }
            
            do
            {
                try await request()
                await onChange()
                dismiss()
            }
            catch
            {
                print("ERROR REVIEW:", error)
                alert = AppAlert(title: "Error", message: "No se pudo guardar el cambio. Inténtalo de nuevo.")
            }
        }
    }
}

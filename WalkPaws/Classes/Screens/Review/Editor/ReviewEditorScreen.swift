import SwiftUI

/// Escribir, editar o borrar la reseña propia.
struct ReviewEditorScreen: View
{
    @StateObject var viewModel: ReviewEditorViewModel
    
    
    // MARK: - Init
    init(subject: ReviewRequest.Subject, name: String, review: Review?, onChange: @escaping () async -> Void = {})
    {
        _viewModel = StateObject(wrappedValue: ReviewEditorViewModel(subject: subject, name: name, review: review, onChange: onChange))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            ReviewEditorView(
                state: viewModel.state,
                onSave: viewModel.save,
                onDelete: viewModel.confirmDelete
            )
        }
    }
}


struct ReviewEditorView: View
{
    @ObservedObject var state: ReviewEditorState
    var onSave: () -> Void = {}
    var onDelete: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            VStack(spacing: 18)
            {
                VStack(spacing: 4)
                {
                    Text(state.review == nil ? .howDidItGo : .yourReview)
                        .font(Fonts.hand(26))
                        .foregroundStyle(Colors.darkGreen)
                        .accessibilityAddTraits(.isHeader)
                    
                    Text(state.name)
                        .style(Styles.detail1)
                }
                
                stars
                commentField
                
                PrimaryButton(title: .post, isLoading: state.isSaving, action: onSave)
                    .opacity(state.rating == 0 ? 0.5 : 1)
                    .disabled(state.rating == 0)
                
                if state.review != nil
                {
                    Button(.deleteReview, action: onDelete)
                        .style(Styles.link)
                        .underline()
                        .disabled(state.isSaving)
                }
            }
            .padding(24)
            .padding(.top, 10)
        }
        .scrollDismissesKeyboard(.interactively)
        .detailScreen(canSwipeBack: !state.isSaving)
    }
    
    private var stars: some View
    {
        HStack(spacing: 8)
        {
            ForEach(1...5, id: \.self)
            {
                value in
                Button { state.rating = value } label:
                {
                    Image(systemName: value <= state.rating ? "star.fill" : "star")
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundStyle(value <= state.rating ? Colors.orange : Colors.lightGreenFooter)
                        .frame(width: 46, height: 46)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(value == 1 ? .oneStar : .starsCount(value))
                .accessibilityAddTraits(value == state.rating ? .isSelected : [])
            }
        }
    }
    
    private var commentField: some View
    {
        TextField(
            .comment,
            text: $state.comment,
            prompt: Text(.tellExperience).foregroundStyle(Colors.lightGreyGreen),
            axis: .vertical
        )
        .lineLimit(4...8)
        .style(Styles.body1)
        .tint(Colors.orange)
        .padding(16)
        .sketchCard(seed: 23)
        .onChange(of: state.comment)
        {
            if state.comment.count > state.maxLength { state.comment = String(state.comment.prefix(state.maxLength)) }
        }
    }
}


// MARK: - Preview
#Preview { ReviewEditorView(state: ReviewEditorState()) }

import SwiftUI

/// Reportes recibidos. Solo para administradores.
struct ReportsScreen: View
{
    @StateObject var viewModel = ReportsViewModel()
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            ReportsView(
                state: viewModel.state,
                onRefresh: viewModel.load,
                onAuthor: viewModel.openAuthor,
                onReview: viewModel.review
            )
        }
        .task { await viewModel.load() }
    }
}


struct ReportsView: View
{
    @ObservedObject var state: ReportsState
    var onRefresh: () async -> Void = {}
    var onAuthor: (Author) -> Void = { _ in }
    var onReview: (UserReport, ReportStatus) -> Void = { _, _ in }
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            LazyVStack(alignment: .leading, spacing: 16)
            {
                Text(.reports).style(Styles.title3).accessibilityAddTraits(.isHeader)
                
                HStack(spacing: 10)
                {
                    tab(.toReview, isReviewed: false)
                    tab(.reviewed, isReviewed: true)
                }
                
                if state.hasError { DoodleMessage(image: .dogSearch, title: .couldntLoad, message: .checkYourConnection).frame(maxWidth: .infinity) }
                else if state.reports == nil { ProgressView().tint(Colors.darkGreen).frame(maxWidth: .infinity, minHeight: 200) }
                else if state.visible.isEmpty { DoodleMessage(image: .dogSit, title: .allClear, message: .noReportsHere).frame(maxWidth: .infinity) }
                
                ForEach(state.visible) { card($0) }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .refreshable { await onRefresh() }
        .detailScreen()
    }
    
    private func tab(_ title: LocalizedStringResource, isReviewed: Bool) -> some View
    {
        Button { state.showsReviewed = isReviewed } label: { SketchChip(title: title, isOn: state.showsReviewed == isReviewed) }
            .buttonStyle(.plain)
            .accessibilityAddTraits(state.showsReviewed == isReviewed ? .isSelected : [])
    }
    
    private func card(_ report: UserReport) -> some View
    {
        let reported = state.accounts[report.reportedId]
        
        return VStack(alignment: .leading, spacing: 12)
        {
            PostAuthor(author: reported?.author, avatarURL: reported?.avatarURL, date: report.createdAt) { if let author = reported?.author { onAuthor(author) } }
            Text(report.reason.title).style(Styles.cellTitle)
            if let details = report.details { Text(details).style(Styles.body2) }
            Text(.reportedBy(state.accounts[report.reporterId]?.name ?? tr(.walkpawsUser))).style(Styles.note)
            
            if report.status == .pending
            {
                HStack(spacing: 12)
                {
                    ProfileButton(title: .noProblem) { onReview(report, .dismissed) }
                    ProfileButton(title: .giveWarning, isFilled: true) { onReview(report, .warned) }
                }
            }
            else { Text(report.status.title).style(Styles.message) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .sketchCard(seed: 31)
    }
}


// MARK: - Preview
#Preview { ReportsView(state: ReportsState()) }

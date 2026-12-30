import SwiftUI

/// Reportar a una persona o a un refugio. Lo revisa un administrador.
struct ReportScreen: View
{
    @StateObject var viewModel: ReportViewModel
    
    
    // MARK: - Init
    init(account: Account)
    {
        _viewModel = StateObject(wrappedValue: ReportViewModel(account: account))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            ReportView(state: viewModel.state, onSend: viewModel.send)
        }
    }
}


struct ReportView: View
{
    @ObservedObject var state: ReportState
    var onSend: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 20)
            {
                VStack(alignment: .leading, spacing: 4)
                {
                    Text(.reportAccount(state.account.name)).style(Styles.title3).accessibilityAddTraits(.isHeader)
                    Text(.reportInfo).style(Styles.text2)
                }
                
                DetailSection(title: .whatHappened)
                {
                    ChipPicker(options: ReportReason.allCases, title: \.title, selection: $state.reason)
                }
                
                SketchTextArea(placeholder: .tellUsMore, text: $state.details, limit: 500, lines: 4...8)
                PrimaryButton(title: .sendReport, isLoading: state.isSending, action: onSend)
            }
            .disabled(state.isSending)
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .scrollDismissesKeyboard(.interactively)
        .detailScreen()
    }
}


// MARK: - Preview
#Preview { ReportView(state: ReportState()) }

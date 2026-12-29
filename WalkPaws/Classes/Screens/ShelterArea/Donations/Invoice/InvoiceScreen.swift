import SwiftUI

/// Entregar la factura de una operación cobrada.
struct InvoiceScreen: View
{
    @StateObject var viewModel: InvoiceViewModel
    
    
    // MARK: - Init
    init(payout: OperationPayout)
    {
        _viewModel = StateObject(wrappedValue: InvoiceViewModel(payout: payout))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            InvoiceView(
                state: viewModel.state,
                onSend: viewModel.send
            )
        }
    }
}


struct InvoiceView: View
{
    @ObservedObject var state: InvoiceState
    var onSend: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            VStack(spacing: 20)
            {
                DoodleArt(.dogSit).frame(height: 150)
                Text(.uploadInvoice).style(Styles.title3).accessibilityAddTraits(.isHeader)
                
                Text(verbatim: "\(state.payout.title) · \(state.payout.amount.euros)").font(Fonts.Manrope.bold(17)).foregroundStyle(Colors.darkGreen)
                
                Text(.invoiceInfo)
                    .style(Styles.text2)
                
                DocumentButton(document: $state.document)
                PrimaryButton(title: .sendInvoice, isLoading: state.isSending, action: onSend)
            }
            .multilineTextAlignment(.center)
            .disabled(state.isSending)
            .padding(24)
        }
        .detailScreen(canSwipeBack: !state.isSending)
    }
}


// MARK: - Preview
#Preview { InvoiceView(state: InvoiceState()) }

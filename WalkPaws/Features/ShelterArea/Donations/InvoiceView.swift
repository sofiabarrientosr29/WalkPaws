import SwiftUI

/// Entregar la factura de una operación cobrada.
struct InvoiceView: View
{
    let payout: OperationPayout
    
    @Environment(ShelterStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    
    @State private var document: PickedDocument?
    @State private var isSending = false
    @State private var alert: AppAlert?
    
    var body: some View
    {
        ScrollView
        {
            VStack(spacing: 20)
            {
                DoodleArt(.dogSit).frame(height: 150)
                Text("Subir factura").font(Fonts.hand(28)).foregroundStyle(Colors.darkGreen).accessibilityAddTraits(.isHeader)
                
                Text("\(payout.title) · \(payout.amount.euros)").font(Fonts.Manrope.bold(17)).foregroundStyle(Colors.darkGreen)
                
                Text("Así quienes han donado saben que el dinero se ha usado bien. Verán que la has entregado, pero no el documento. Una vez enviada no se puede cambiar.")
                    .font(Fonts.Manrope.medium(15))
                    .foregroundStyle(Colors.green)
                
                DocumentButton(document: $document)
                PrimaryButton(title: tr("Enviar factura"), isLoading: isSending, action: send)
            }
            .multilineTextAlignment(.center)
            .disabled(isSending)
            .padding(24)
        }
        .detailScreen(canSwipeBack: !isSending)
        .appAlert($alert)
    }
    
    private func send()
    {
        guard let document else
        {
            alert = AppAlert(title: tr("Falta la factura"), message: tr("Adjunta una foto o un PDF de la factura."))
            return
        }
        
        isSending = true
        
        Task
        {
            defer { isSending = false }
            
            do
            {
                try await ShelterAccountRequest.shared.sendInvoice(document, payoutId: payout.id)
                await store.load()
                dismiss()
            }
            catch
            {
                print("ERROR INVOICE:", error)
                alert = AppAlert(title: tr("No se pudo enviar"), message: ShelterAccountRequest.message(for: error))
            }
        }
    }
}

import SwiftUI

struct InvoiceCard: View
{
    @ObservedObject var state: ShelterDonationsState
    let payout: OperationPayout
    let onInvoice: (OperationPayout) -> Void
    
    var body: some View
    {
        VStack(alignment: .leading, spacing: 10)
        {
            HStack(alignment: .firstTextBaseline)
            {
                Text(verbatim: "\(state.store.dog(payout.dogId)?.name ?? "") · \(payout.title)").style(Styles.cellTitle)
                Spacer(minLength: 8)
                Text(payout.amount.euros).style(Styles.card)
            }
            
            let date = payout.invoiceDueAt.formatted(.dateTime.day().month(.wide).locale(LanguageManager.shared.locale))
            Label { Text(payout.isOverdue ? .invoiceOverdueInfo(date) : .dueUntil(date)) } icon: { Image(payout.isOverdue ? .icnWarning : .icnClock).iconSize(17) }
                .font(Fonts.Manrope.bold(14))
                .foregroundStyle(payout.isOverdue ? Colors.orange : Colors.green)
            
            if let note = state.store.invoiceNotes[payout.id]
            {
                Text(.uploadInvoiceAgain(note)).style(Styles.body2)
            }
            
            PrimaryButton(title: .uploadInvoice) { onInvoice(payout) }
        }
        .padding(16)
        .sketchCard(fill: payout.isOverdue ? Colors.softOrange : Colors.softYellow, seed: 25)
    }
}

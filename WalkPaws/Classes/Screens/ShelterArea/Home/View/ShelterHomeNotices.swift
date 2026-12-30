import SwiftUI

struct ShelterHomeNotices: View
{
    let onDonations: () -> Void
    
    var body: some View
    {
        ForEach(ShelterManager.shared.pendingInvoices)
        {
            payout in
            let date = payout.invoiceDueAt.formatted(.dateTime.day().month(.wide).locale(LanguageManager.shared.locale))
            
            notice(
                payout.isOverdue ? .overdueInvoice : .pendingInvoice,
                payout.isOverdue ? .operationInvoiceOverdue(payout.title, date) : .operationInvoiceDue(payout.title, date),
                icon: payout.isOverdue ? .icnWarning : .icnDocument,
                fill: payout.isOverdue ? Colors.softOrange : Colors.softYellow,
                action: onDonations
            )
        }
        
        ForEach(ShelterManager.shared.collectableDogs)
        {
            dog in
            notice(.dogReachedGoal(dog.name), .canCollectOperation, icon: .icnParty, fill: Colors.leaf, action: onDonations)
        }
    }
    
    private func notice(_ title: LocalizedStringResource, _ detail: LocalizedStringResource, icon: ImageResource, fill: Color, action: @escaping () -> Void) -> some View
    {
        Button(action: action)
        {
            HStack(spacing: 12)
            {
                Image(icon).iconSize(29).foregroundStyle(Colors.orange).frame(width: 30)
                
                VStack(alignment: .leading, spacing: 1)
                {
                    Text(title).style(Styles.cellTitle)
                    Text(detail).style(Styles.text3)
                }
                .multilineTextAlignment(.leading)
                
                Spacer(minLength: 0)
                Image(.icnChevronRight).iconSize(18).foregroundStyle(Colors.darkGreen)
            }
            .padding(14)
            .sketchCard(fill: fill, seed: UInt64(title.key.count + 8))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

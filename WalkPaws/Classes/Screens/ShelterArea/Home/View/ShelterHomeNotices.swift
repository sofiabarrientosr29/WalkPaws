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
                icon: payout.isOverdue ? "exclamationmark.triangle.fill" : "doc.text.fill",
                fill: payout.isOverdue ? Colors.softOrange : Colors.softYellow,
                action: onDonations
            )
        }
        
        ForEach(ShelterManager.shared.collectableDogs)
        {
            dog in
            notice(.dogReachedGoal(dog.name), .canCollectOperation, icon: "party.popper.fill", fill: Colors.leaf, action: onDonations)
        }
    }
    
    private func notice(_ title: LocalizedStringResource, _ detail: LocalizedStringResource, icon: String, fill: Color, action: @escaping () -> Void) -> some View
    {
        Button(action: action)
        {
            HStack(spacing: 12)
            {
                Image(systemName: icon).font(.system(size: 22, weight: .semibold)).foregroundStyle(Colors.orange).frame(width: 30)
                
                VStack(alignment: .leading, spacing: 1)
                {
                    Text(title).style(Styles.cellTitle)
                    Text(detail).style(Styles.text3)
                }
                .multilineTextAlignment(.leading)
                
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.system(size: 14, weight: .bold)).foregroundStyle(Colors.darkGreen)
            }
            .padding(14)
            .sketchCard(fill: fill, seed: UInt64(title.key.count + 8))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

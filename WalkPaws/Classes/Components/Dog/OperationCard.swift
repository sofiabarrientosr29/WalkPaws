import SwiftUI

/// Recaudación de una operación: lo conseguido, el objetivo y el porcentaje.
struct OperationCard: View
{
    let title: String
    let raised: Int
    let cost: Int
    /// Si el refugio ya lo ha cobrado.
    var payout: OperationPayout?
    /// En la zona del refugio no se explica cómo donar.
    var isForShelter = false
    /// Sin acción solo informa.
    var onDonate: (() -> Void)?
    
    private var progress: Double { min(1, Double(raised) / Double(cost)) }
    private var isDone: Bool { raised >= cost }
    
    var body: some View
    {
        VStack(alignment: .leading, spacing: 12)
        {
            HStack(alignment: .top, spacing: 10)
            {
                Image(systemName: isDone ? "checkmark.seal.fill" : "cross.case.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(isDone ? Colors.green : Colors.orange)
                    .accessibilityHidden(true)
                
                Text(title)
                    .style(Styles.card)
                    .accessibilityAddTraits(.isHeader)
                
                Spacer(minLength: 0)
                
                // Hacia abajo, para no enseñar un 100 % antes de tiempo.
                Text((progress * 100).rounded(.down) / 100, format: .percent.precision(.fractionLength(0)))
                    .style(Styles.number)
            }
            
            SketchProgress(value: progress, color: isDone ? Colors.lightGreenFooter : Colors.orange)
            
            Text(.amountOfTotal(raised.euros, cost.euros))
                .font(Fonts.Manrope.bold(17))
                .foregroundStyle(Colors.darkGreen)
            
            if isDone
            {
                Text(isForShelter ? .achieved : .goalReached)
                    .style(Styles.text3)
                
                if let payout { invoiceStatus(payout) }
            }
            else
            {
                let missing = (cost - raised).euros
                
                Text(isForShelter ? .amountLeft(missing) : .missingToGoal(missing))
                    .style(Styles.text3)
                
                if let onDonate { DonateButton(action: onDonate).frame(maxWidth: .infinity) }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .sketchCard(fill: isDone ? Colors.leaf : Colors.softOrange, seed: 31)
        .accessibilityElement(children: .contain)
    }
    
    /// Para que quien dona sepa si el refugio ha justificado el gasto.
    private func invoiceStatus(_ payout: OperationPayout) -> some View
    {
        let date = (payout.invoiceAt ?? payout.invoiceDueAt).formatted(.dateTime.day().month(.wide).locale(LanguageManager.shared.locale))
        
        let text: LocalizedStringResource = if payout.isOverdue { .invoiceMissingSince(date) }
        else if payout.isPending { .collectedInvoiceDue(date) }
        else { .invoiceSubmittedOn(date) }
        
        return Label(text, systemImage: payout.isOverdue ? "exclamationmark.triangle.fill" : payout.isPending ? "clock" : "doc.text.fill")
            .font(Fonts.Manrope.bold(13))
            .foregroundStyle(payout.isOverdue ? Colors.orange : Colors.darkGreen)
    }
}

struct DonateButton: View
{
    let action: () -> Void
    
    var body: some View
    {
        Button(action: action)
        {
            Label(.donatePoints, systemImage: "heart.fill")
                .font(Fonts.Manrope.bold(15))
                .lineLimit(1)
                .fixedSize()
                .foregroundStyle(Colors.beis)
                .padding(.horizontal, 18)
                .frame(height: 46)
                .background(Colors.darkGreen, in: SketchShape(radius: 23, seed: 6))
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
    }
}

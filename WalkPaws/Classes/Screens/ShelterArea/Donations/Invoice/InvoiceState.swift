import Combine
import Foundation

class InvoiceState: ObservableObject
{
    @Published var payout = OperationPayout()
    @Published var document: PickedDocument?
    @Published var isSending = false
}

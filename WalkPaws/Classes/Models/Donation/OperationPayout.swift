import Foundation

/// Cobro ficticio de una operación. Después hay que entregar la factura.
struct OperationPayout: Identifiable
{
    var id = UUID()
    var dogId = UUID()
    var title = ""
    var amount = 0
    var collectedAt = Date.now
    var invoiceDueAt = Date.now
    var invoiceAt: Date?
    
    
    // MARK: - Mapping
    static func mapping(_ params: Params) -> OperationPayout
    {
        var payout = OperationPayout()
        
        payout.id = UUID(params["id"] as? String) ?? payout.id
        payout.dogId = UUID(params["dog_id"] as? String) ?? payout.dogId
        payout.title = params["title"] as? String ?? ""
        payout.amount = params["amount"] as? Int ?? 0
        payout.collectedAt = (params["collected_at"] as? String)?.toDate() ?? payout.collectedAt
        payout.invoiceDueAt = (params["invoice_due_at"] as? String)?.toDate() ?? payout.invoiceDueAt
        payout.invoiceAt = (params["invoice_at"] as? String)?.toDate()
        
        return payout
    }
    
    static func mappingArray(_ params: [Params]) -> [OperationPayout]
    {
        params.map { OperationPayout.mapping($0) }
    }
    
    
    // MARK: - Others
    var isPending: Bool { invoiceAt == nil }
    var isOverdue: Bool { isPending && invoiceDueAt < .now }
}

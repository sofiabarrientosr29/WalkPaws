import Foundation

/// Reporte de una cuenta sobre otra. Solo lo ven los administradores.
struct UserReport: Identifiable
{
    var id = UUID()
    var reporterId = UUID()
    var reportedId = UUID()
    var reason = ReportReason.other
    var details: String?
    var status = ReportStatus.pending
    var createdAt = Date.now
    
    
    // MARK: - Mapping
    static func mapping(_ params: Params) -> UserReport
    {
        var report = UserReport()
        
        report.id = UUID(params["id"] as? String) ?? report.id
        report.reporterId = UUID(params["reporter_id"] as? String) ?? report.reporterId
        report.reportedId = UUID(params["reported_id"] as? String) ?? report.reportedId
        report.reason = ReportReason(rawValue: params["reason"] as? String ?? "") ?? .other
        report.details = params["details"] as? String
        report.status = ReportStatus(rawValue: params["status"] as? String ?? "") ?? .pending
        report.createdAt = (params["created_at"] as? String)?.toDate() ?? report.createdAt
        
        return report
    }
    
    static func mappingArray(_ params: [Params]) -> [UserReport]
    {
        params.map { UserReport.mapping($0) }
    }
}

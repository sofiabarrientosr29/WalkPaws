import Foundation
import Supabase

/// Solicitud para abrir una cuenta de refugio. Se aprueba desde Supabase.
struct ShelterApplication
{
    var name = ""
    var cif = ""
    var address = ""
    var city = ""
    var latitude = 0.0
    var longitude = 0.0
    var phone = ""
    var description: String?
    var status = ApplicationStatus.pending
    /// Motivo, si se rechazó.
    var note: String?
    var createdAt = Date.now
    
    
    // MARK: - Mapping
    static func mapping(_ params: Params) -> ShelterApplication
    {
        var application = ShelterApplication()
        
        application.name = params["name"] as? String ?? ""
        application.cif = params["cif"] as? String ?? ""
        application.address = params["address"] as? String ?? ""
        application.city = params["city"] as? String ?? ""
        application.latitude = params["latitude"] as? Double ?? 0
        application.longitude = params["longitude"] as? Double ?? 0
        application.phone = params["phone"] as? String ?? ""
        application.description = params["description"] as? String
        application.status = ApplicationStatus.from(params["status"] as? String)
        application.note = params["note"] as? String
        application.createdAt = (params["created_at"] as? String)?.toDate() ?? application.createdAt
        
        return application
    }
    
    static func mappingArray(_ params: [Params]) -> [ShelterApplication]
    {
        params.map { ShelterApplication.mapping($0) }
    }
    
    func unmapping() -> [String: AnyJSON]
    {
        [
            "p_name": .string(name),
            "p_cif": .string(cif),
            "p_address": .string(address),
            "p_city": .string(city),
            "p_latitude": .double(latitude),
            "p_longitude": .double(longitude),
            "p_phone": .string(phone),
            "p_description": .string(description ?? "")
        ]
    }
}

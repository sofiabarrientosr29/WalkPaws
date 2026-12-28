import Foundation
import Supabase

/// Lo que hace un refugio con su cuenta. Supabase comprueba siempre que los perros sean suyos.
class ShelterAccountRequest
{
    static let shared = ShelterAccountRequest()
    private let client = SupabaseManager.shared.client
    
    private var photos: StorageFileApi { client.storage.from("shelter-photos") }
    private var documents: StorageFileApi { client.storage.from("shelter-documents") }
    private let photosURL = "\(SupabaseManager.url)/storage/v1/object/public/shelter-photos/"
    
    // MARK: - Application
    func getApplication() async throws -> ShelterApplication?
    {
        let list: [ShelterApplication] = try await client.from("shelter_requests").select().execute().value
        return list.first
    }
    
    func sendApplication(name: String, cif: String, address: String, city: String, latitude: Double, longitude: Double, phone: String, description: String, document: PickedDocument) async throws
    {
        try await withUploaded(document)
        {
            path in
            try await client.rpc("submit_shelter_request", params: [
                "p_name": AnyJSON.string(name),
                "p_cif": .string(cif),
                "p_address": .string(address),
                "p_city": .string(city),
                "p_latitude": .double(latitude),
                "p_longitude": .double(longitude),
                "p_phone": .string(phone),
                "p_description": .string(description),
                "p_document_path": .string(path)
            ])
            .execute()
        }
    }
    
    func cancelApplication() async throws
    {
        try await client.rpc("cancel_shelter_request").execute()
    }
    
    // MARK: - Shelter
    func getMyShelter() async throws -> Shelter
    {
        let userId = try await client.auth.user().id
        return try await client.from("shelters").select().eq("profile_id", value: userId.uuidString).single().execute().value
    }
    
    func updateShelter(_ shelter: Shelter, description: String, phone: String, photo: Data?, cover: Data?) async throws
    {
        var values: [String: AnyJSON] = [
            "description": description.isEmpty ? .null : .string(description),
            "phone": phone.isEmpty ? .null : .string(phone)
        ]
        
        var uploaded: [String] = []
        
        do
        {
            if let photo
            {
                let url = try await uploadPhoto(photo)
                uploaded.append(url)
                values["profile_image_url"] = .string(url)
            }
            
            if let cover
            {
                let url = try await uploadPhoto(cover)
                uploaded.append(url)
                values["banner_image_url"] = .string(url)
            }
            
            let _: Shelter = try await client.from("shelters").update(values).eq("id", value: shelter.id.uuidString).select().single().execute().value
        }
        catch
        {
            await removePhotos(uploaded)
            throw error
        }
        
        await removePhotos([photo == nil ? nil : shelter.profile_image_url, cover == nil ? nil : shelter.banner_image_url].compactMap(\.self))
    }
    
    // MARK: - Dogs
    func getDogs(_ shelterId: UUID) async throws -> [Dog]
    {
        try await client
            .from("dogs")
            .select("*, shelter:shelters(*)")
            .eq("shelter_id", value: shelterId.uuidString)
            .order("name")
            .execute()
            .value
    }
    
    /// Añade el perro o guarda sus cambios. Las fotos nuevas se suben antes; las quitadas se borran después.
    func saveDog(_ draft: DogDraft, dog: Dog?, shelterId: UUID) async throws
    {
        var uploaded: [String] = [], urls: [String] = []
        
        do
        {
            for photo in draft.photos
            {
                switch photo.source
                {
                case .saved(let url): urls.append(url)
                case .new(let data):
                    let url = try await uploadPhoto(data)
                    uploaded.append(url)
                    urls.append(url)
                }
            }
            
            var values = draft.values
            values["photo_urls"] = .array(urls.map(AnyJSON.string))
            
            if let dog
            {
                try await client.from("dogs").update(values, returning: .minimal).eq("id", value: dog.id.uuidString).execute()
            }
            else
            {
                values["shelter_id"] = .string(shelterId.uuidString)
                try await client.from("dogs").insert(values, returning: .minimal).execute()
            }
        }
        catch
        {
            await removePhotos(uploaded)
            throw error
        }
        
        if let dog { await removePhotos(dog.photo_urls.filter { !urls.contains($0) }) }
    }
    
    func archiveDog(_ id: UUID) async throws
    {
        try await client.rpc("archive_dog", params: ["p_dog_id": id.uuidString]).execute()
    }
    
    /// Para los paseos que se hacen sin la app.
    func markWalked(_ id: UUID) async throws
    {
        try await client.rpc("mark_dog_walked", params: ["p_dog_id": id.uuidString]).execute()
    }
    
    // MARK: - Walks and donations
    func getWalks(_ shelterId: UUID) async throws -> [ShelterWalk]
    {
        try await client
            .from("walks")
            .select("id, user_id, dog_id, status, started_at, ended_at, distance_m")
            .eq("shelter_id", value: shelterId.uuidString)
            .neq("status", value: "cancelled")
            .order("started_at", ascending: false)
            .limit(1000)
            .execute()
            .value
    }
    
    func getDonations() async throws -> [ShelterDonation]
    {
        try await client.rpc("get_shelter_donations").execute().value
    }
    
    func getPayouts(_ shelterId: UUID) async throws -> [OperationPayout]
    {
        try await payouts("shelter_id", shelterId)
    }
    
    func getPayouts(dogId: UUID) async throws -> [OperationPayout]
    {
        try await payouts("dog_id", dogId)
    }
    
    /// Motivos de las facturas que hay que volver a subir.
    func getInvoiceNotes() async throws -> [UUID: String]
    {
        struct Row: Decodable { let id: UUID; let note: String }
        let rows: [Row] = try await client.rpc("get_invoice_notes").execute().value
        return Dictionary(rows.map { ($0.id, $0.note) }) { $1 }
    }
    
    func collect(_ dogId: UUID) async throws
    {
        try await client.rpc("collect_operation", params: ["p_dog_id": dogId.uuidString]).execute()
    }
    
    func sendInvoice(_ document: PickedDocument, payoutId: UUID) async throws
    {
        try await withUploaded(document)
        {
            path in
            try await client.rpc("submit_invoice", params: ["p_payout_id": payoutId.uuidString, "p_path": path]).execute()
        }
    }
    
    private func payouts(_ column: String, _ id: UUID) async throws -> [OperationPayout]
    {
        try await client
            .from("operation_payouts")
            .select("id, dog_id, title, amount, collected_at, invoice_due_at, invoice_at")
            .eq(column, value: id.uuidString)
            .order("collected_at", ascending: false)
            .execute()
            .value
    }
    
    // MARK: - Files
    // Supabase solo deja escribir en la carpeta que lleva el id de la cuenta, en minúsculas.
    private func newPath(_ fileExtension: String) async throws -> String
    {
        let userId = try await client.auth.user().id
        return "\(userId.uuidString)/\(UUID().uuidString).\(fileExtension)".lowercased()
    }
    
    private func uploadPhoto(_ jpeg: Data) async throws -> String
    {
        let path = try await newPath("jpg")
        try await photos.upload(path, data: jpeg, options: FileOptions(contentType: "image/jpeg"))
        return photosURL + path
    }
    
    private func removePhotos(_ urls: [String]) async
    {
        let paths = urls.filter { $0.hasPrefix(photosURL) }.map { String($0.dropFirst(photosURL.count)) }
        if !paths.isEmpty { _ = try? await photos.remove(paths: paths) }
    }
    
    /// Si lo que va después falla, el documento no se queda guardado.
    private func withUploaded(_ document: PickedDocument, _ action: (String) async throws -> Void) async throws
    {
        let path = try await newPath(document.kind == .pdf ? "pdf" : "jpg")
        try await documents.upload(path, data: document.data, options: FileOptions(contentType: document.kind == .pdf ? "application/pdf" : "image/jpeg"))
        
        do { try await action(path) }
        catch
        {
            _ = try? await documents.remove(paths: [path])
            throw error
        }
    }
}

// MARK: - Errores
extension ShelterAccountRequest
{
    static func message(for error: Error) -> String
    {
        switch (error as? PostgrestError)?.message
        {
        case "cif_in_use": tr("Ya hay una solicitud con ese CIF.")
        case "already_sent": tr("Ya has enviado tu solicitud.")
        case "operation_locked": tr("La operación ya ha recibido donaciones: no se puede cambiar.")
        case "invoice_pending": tr("Antes tienes que entregar la factura de la operación anterior.")
        case "invoice_overdue": tr("Tienes una factura atrasada. Entrégala para seguir recaudando.")
        case "operation_open": tr("Tiene una operación con donaciones sin cobrar.")
        case "dog_walking": tr("Ahora mismo está de paseo. Espera a que vuelva.")
        default: tr("Revisa tu conexión e inténtalo de nuevo.")
        }
    }
}

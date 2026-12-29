import Foundation
import Supabase

/// Lo que hace un refugio con su cuenta. Supabase comprueba siempre que los perros sean suyos.
class ShelterAccountRequest: Request
{
    static let path = "shelters"
    static let photos = "shelter-photos"
    static let documents = "shelter-documents"
    
    
    // MARK: - Methods
    // MARK: - Application
    func getApplication() async throws -> ShelterApplication?
    {
        let list = ShelterApplication.mappingArray(try await getArray(client.from("shelter_requests").select()))
        return list.first
    }
    
    func sendApplication(_ application: ShelterApplication, document: PickedDocument) async throws
    {
        try await withUploaded(document)
        {
            path in
            var params = application.unmapping()
            params["p_document_path"] = .string(path)
            try await makeRequest(client.rpc("submit_shelter_request", params: params))
        }
    }
    
    func cancelApplication() async throws
    {
        try await makeRequest(client.rpc("cancel_shelter_request"))
    }
    
    // MARK: - Shelter
    func getMyShelter() async throws -> Shelter
    {
        let userId = try await getUserId()
        return Shelter.mapping(try await getObject(client.from(Self.path).select().eq("profile_id", value: userId.uuidString).single()))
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
            
            _ = try await getObject(client.from(Self.path).update(values).eq("id", value: shelter.id.uuidString).select().single())
        }
        catch
        {
            await removePhotos(uploaded)
            throw error
        }
        
        await removePhotos([photo == nil ? nil : shelter.profileImageUrl, cover == nil ? nil : shelter.bannerImageUrl].compactMap(\.self))
    }
    
    // MARK: - Dogs
    func getDogs(_ shelterId: UUID) async throws -> [Dog]
    {
        let params = try await getArray(client
            .from("dogs")
            .select("*, shelter:shelters(*)")
            .eq("shelter_id", value: shelterId.uuidString)
            .order("name"))
        
        return Dog.mappingArray(params)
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
            
            var values = draft.unmapping()
            values["photo_urls"] = .array(urls.map(AnyJSON.string))
            
            if let dog
            {
                try await makeRequest(client.from("dogs").update(values, returning: .minimal).eq("id", value: dog.id.uuidString))
            }
            else
            {
                values["shelter_id"] = .string(shelterId.uuidString)
                try await makeRequest(client.from("dogs").insert(values, returning: .minimal))
            }
        }
        catch
        {
            await removePhotos(uploaded)
            throw error
        }
        
        if let dog { await removePhotos(dog.photoUrls.filter { !urls.contains($0) }) }
    }
    
    func archiveDog(_ id: UUID) async throws
    {
        try await makeRequest(client.rpc("archive_dog", params: ["p_dog_id": id.uuidString]))
    }
    
    /// Para los paseos que se hacen sin la app.
    func markWalked(_ id: UUID) async throws
    {
        try await makeRequest(client.rpc("mark_dog_walked", params: ["p_dog_id": id.uuidString]))
    }
    
    // MARK: - Walks and donations
    func getWalks(_ shelterId: UUID) async throws -> [ShelterWalk]
    {
        let params = try await getArray(client
            .from("walks")
            .select("id, user_id, dog_id, status, started_at, ended_at, distance_m")
            .eq("shelter_id", value: shelterId.uuidString)
            .neq("status", value: "cancelled")
            .order("started_at", ascending: false)
            .limit(1000))
        
        return ShelterWalk.mappingArray(params)
    }
    
    func getDonations() async throws -> [ShelterDonation]
    {
        ShelterDonation.mappingArray(try await getArray(client.rpc("get_shelter_donations")))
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
        let params = try await getArray(client.rpc("get_invoice_notes"))
        
        return params.reduce(into: [:])
        {
            notes, row in
            if let id = UUID(row["id"] as? String) { notes[id] = row["note"] as? String }
        }
    }
    
    func collect(_ dogId: UUID) async throws
    {
        try await makeRequest(client.rpc("collect_operation", params: ["p_dog_id": dogId.uuidString]))
    }
    
    func sendInvoice(_ document: PickedDocument, payoutId: UUID) async throws
    {
        try await withUploaded(document)
        {
            path in
            try await makeRequest(client.rpc("submit_invoice", params: ["p_payout_id": payoutId.uuidString, "p_path": path]))
        }
    }
    
    private func payouts(_ column: String, _ id: UUID) async throws -> [OperationPayout]
    {
        let params = try await getArray(client
            .from("operation_payouts")
            .select("id, dog_id, title, amount, collected_at, invoice_due_at, invoice_at")
            .eq(column, value: id.uuidString)
            .order("collected_at", ascending: false))
        
        return OperationPayout.mappingArray(params)
    }
    
    // MARK: - Files
    // Supabase solo deja escribir en la carpeta que lleva el id de la cuenta, en minúsculas.
    private func newPath(_ fileExtension: String) async throws -> String
    {
        let userId = try await getUserId()
        return "\(userId.uuidString)/\(UUID().uuidString).\(fileExtension)".lowercased()
    }
    
    private func uploadPhoto(_ jpeg: Data) async throws -> String
    {
        let path = try await newPath("jpg")
        try await upload(jpeg, to: path, bucket: Self.photos, contentType: "image/jpeg")
        return Urls.shelterPhotos + path
    }
    
    private func removePhotos(_ urls: [String]) async
    {
        await removeFiles(urls.filter { $0.hasPrefix(Urls.shelterPhotos) }.map { String($0.dropFirst(Urls.shelterPhotos.count)) }, bucket: Self.photos)
    }
    
    /// Si lo que va después falla, el documento no se queda guardado.
    private func withUploaded(_ document: PickedDocument, _ action: (String) async throws -> Void) async throws
    {
        let path = try await newPath(document.kind == .pdf ? "pdf" : "jpg")
        try await upload(document.data, to: path, bucket: Self.documents, contentType: document.kind == .pdf ? "application/pdf" : "image/jpeg")
        
        do { try await action(path) }
        catch
        {
            await removeFiles([path], bucket: Self.documents)
            throw error
        }
    }
}

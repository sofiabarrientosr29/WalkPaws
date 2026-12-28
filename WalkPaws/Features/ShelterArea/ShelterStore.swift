import Foundation
import Observation

/// Datos del refugio que comparten todas sus pantallas.
@Observable
final class ShelterStore
{
    private(set) var shelter: Shelter?
    private(set) var dogs: [Dog] = []
    private(set) var walks: [ShelterWalk] = []
    private(set) var walkers: [UUID: PublicProfile] = [:]
    private(set) var avatarURLs: [String: URL] = [:]
    private(set) var donations: [ShelterDonation] = []
    private(set) var payouts: [OperationPayout] = []
    private(set) var invoiceNotes: [UUID: String] = [:]
    private(set) var hasError = false
    
    /// También los archivados, para que el historial conserve su nombre y su foto.
    private var allDogs: [UUID: Dog] = [:]
    
    var hasLoaded: Bool { shelter != nil }
    
    func load() async
    {
        do
        {
            let shelter = try await ShelterAccountRequest.shared.getMyShelter()
            
            async let dogs = ShelterAccountRequest.shared.getDogs(shelter.id)
            async let walks = ShelterAccountRequest.shared.getWalks(shelter.id)
            async let donations = ShelterAccountRequest.shared.getDonations()
            async let payouts = ShelterAccountRequest.shared.getPayouts(shelter.id)
            async let notes = ShelterAccountRequest.shared.getInvoiceNotes()
            let result = try await (dogs, walks, donations, payouts, notes)
            
            allDogs = Dictionary(result.0.map { ($0.id, $0) }) { $1 }
            self.dogs = result.0.filter { $0.archived_at == nil }
            self.walks = result.1
            self.donations = result.2
            self.payouts = result.3
            invoiceNotes = result.4
            self.shelter = shelter
            hasError = false
            
            await loadWalkers()
        }
        catch
        {
            guard !Task.isCancelled else { return }
            print("ERROR LOAD SHELTER:", error)
            hasError = true
        }
    }
    
    // MARK: - Consultas
    func dog(_ id: UUID) -> Dog? { allDogs[id] }
    func walks(of dogId: UUID) -> [ShelterWalk] { walks.filter { $0.dog_id == dogId } }
    
    var waitingDogs: [Dog]
    {
        dogs.filter(\.needsWalk).sorted { ($0.last_walk_at ?? .distantPast) < ($1.last_walk_at ?? .distantPast) }
    }
    
    var walksThisWeek: Int
    {
        let start = Date.now.addingTimeInterval(-7 * 86400)
        return walks.filter { $0.status == .completed && $0.started_at > start }.count
    }
    
    /// Operaciones con todo el dinero reunido y sin cobrar.
    var collectableDogs: [Dog] { dogs.filter { $0.operationLeft == 0 && $0.operation_collected_at == nil } }
    var raisingDogs: [Dog] { dogs.filter { ($0.operationLeft ?? 0) > 0 } }
    var pendingInvoices: [OperationPayout] { payouts.filter(\.isPending).sorted { $0.invoice_due_at < $1.invoice_due_at } }
    
    private func loadWalkers() async
    {
        let ids = Array(Set(walks.map(\.user_id)))
        guard let profiles = try? await ProfileRequest.shared.getProfiles(ids) else { return }
        
        walkers = Dictionary(profiles.map { ($0.id, $0) }) { $1 }
        avatarURLs = (try? await PostRequest.shared.getAvatarURLs(profiles.compactMap(\.avatar_path))) ?? [:]
    }
}

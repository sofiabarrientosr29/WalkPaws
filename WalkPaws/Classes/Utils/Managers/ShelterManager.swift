import Foundation
import Observation

/// Datos del refugio que comparten todas sus pantallas.
@MainActor
@Observable
final class ShelterManager
{
  private(set) static var shared = ShelterManager()
  static func reset() { shared = ShelterManager() }
  
  private(set) var shelter: Shelter?
  private(set) var dogs: [Dog] = []
  private(set) var walks: [ShelterWalk] = []
  /// Quienes han paseado o donado a sus perros.
  private(set) var people: [UUID: PublicProfile] = [:]
  private(set) var avatarURLs: [String: URL] = [:]
  private(set) var donations: [ShelterDonation] = []
  private(set) var payouts: [OperationPayout] = []
  private(set) var invoiceNotes: [UUID: String] = [:]
  private(set) var followers: Int?
  private(set) var hasError = false
  
  /// También los archivados, para que el historial conserve su nombre y su foto.
  private var allDogs: [UUID: Dog] = [:]
  
  var hasLoaded: Bool { shelter != nil }
  
  func load() async
  {
    do
    {
      let shelter = try await ShelterAccountRequest().getMyShelter()
      
      async let dogs = ShelterAccountRequest().getDogs(shelter.id)
      async let walks = ShelterAccountRequest().getWalks(shelter.id)
      async let donations = ShelterAccountRequest().getDonations()
      async let payouts = ShelterAccountRequest().getPayouts(shelter.id)
      async let notes = ShelterAccountRequest().getInvoiceNotes()
      let result = try await (dogs, walks, donations, payouts, notes)
      
      allDogs = Dictionary(result.0.map { ($0.id, $0) }) { $1 }
      self.dogs = result.0.filter { $0.archivedAt == nil }
      self.walks = result.1
      self.donations = result.2
      self.payouts = result.3
      invoiceNotes = result.4
      self.shelter = shelter
      hasError = false
      
      await loadPeople()
      if let count = try? await ShelterRequest().getFollowers(shelter.id) { followers = count }
    }
    catch
    {
      guard !Task.isCancelled else { return }
      hasError = true
    }
  }
  
  /// Datos inventados, solo para las previews.
  func preview(shelter: Shelter, dogs: [Dog], walks: [ShelterWalk], people: [UUID: PublicProfile], payouts: [OperationPayout])
  {
    self.shelter = shelter
    self.dogs = dogs
    self.walks = walks
    self.people = people
    self.payouts = payouts
    allDogs = Dictionary(dogs.map { ($0.id, $0) }) { $1 }
  }
  
  // MARK: - Consultas
  func dog(_ id: UUID) -> Dog? { allDogs[id] }
  func avatarURL(of profile: PublicProfile?) -> URL? { profile?.avatarPath.flatMap { avatarURLs[$0] } }
  /// El cobro de su operación, si ya se ha hecho.
  func payout(of dog: Dog) -> OperationPayout? { dog.operationCollectedAt == nil ? nil : payouts.first { $0.dogId == dog.id } }
  func walks(of dogId: UUID) -> [ShelterWalk] { walks.filter { $0.dogId == dogId } }
  
  var waitingDogs: [Dog]
  {
    dogs.filter(\.needsWalk).sorted { ($0.lastWalkAt ?? .distantPast) < ($1.lastWalkAt ?? .distantPast) }
  }
  
  var walksThisWeek: Int
  {
    let start = Date.now.addingTimeInterval(-7 * 86400)
    return walks.filter { $0.status == .completed && $0.startedAt > start }.count
  }
  
  /// Operaciones con todo el dinero reunido y sin cobrar.
  var collectableDogs: [Dog] { dogs.filter { $0.operationLeft == 0 && $0.operationCollectedAt == nil } }
  var raisingDogs: [Dog] { dogs.filter { ($0.operationLeft ?? 0) > 0 } }
  var pendingInvoices: [OperationPayout] { payouts.filter(\.isPending).sorted { $0.invoiceDueAt < $1.invoiceDueAt } }
  
  private func loadPeople() async
  {
    let ids = Array(Set(walks.map(\.userId) + donations.map(\.userId)))
    guard let profiles = try? await ProfileRequest().getProfiles(ids) else { return }
    
    people = Dictionary(profiles.map { ($0.id, $0) }) { $1 }
    avatarURLs = (try? await PostRequest().getAvatarURLs(profiles.compactMap(\.avatarPath))) ?? [:]
  }
}

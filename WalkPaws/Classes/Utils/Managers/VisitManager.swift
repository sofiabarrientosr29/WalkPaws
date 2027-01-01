import Foundation
import Observation

/// Visitas del calendario, compartidas por Inicio y sus pantallas.
@MainActor
@Observable
final class VisitManager
{
  private(set) static var shared = VisitManager()
  
  private(set) var visits: [Visit] = []
  private(set) var visitors: [UUID: PublicProfile] = [:]
  private(set) var avatarURLs: [String: URL] = [:]
  private(set) var hasLoaded = false
  private(set) var hasError = false
  
  var isShelter: Bool { AppSingleton.shared.isShelter }
  
  static func reset() { shared = VisitManager() }
  
  func load() async
  {
    do
    {
      let list = try await VisitRequest().getVisits()
      // Quien cancela ya lo sabe; al refugio sí le interesa verlo.
      visits = isShelter ? list : list.filter { $0.status != .cancelled }
      hasLoaded = true
      hasError = false
      if isShelter { await loadVisitors() } else { await ReminderManager.update(visits) }
    }
    catch
    {
      guard !Task.isCancelled else { return }
      hasError = true
    }
  }
  
  /// Datos inventados, solo para las previews.
  func preview(visits: [Visit], visitors: [UUID: PublicProfile])
  {
    self.visits = visits
    self.visitors = visitors
    hasLoaded = true
  }
  
  func visits(on day: Date) -> [Visit] { visits.filter { Calendar.current.isDate($0.startsAt, inSameDayAs: day) } }
  func hasVisits(on day: Date) -> Bool { visits(on: day).contains(where: \.isOpen) }
  
  var upcoming: [Visit] { visits.filter { $0.isOpen && $0.endsAt > .now } }
  /// Las que esperan la respuesta del refugio.
  var unanswered: [Visit] { visits.filter { $0.status == .pending && $0.isOpen } }
  
  private func loadVisitors() async
  {
    let ids = Array(Set(visits.map(\.userId)))
    guard let profiles = try? await ProfileRequest().getProfiles(ids) else { return }
    
    visitors = Dictionary(profiles.map { ($0.id, $0) }) { $1 }
    avatarURLs = (try? await PostRequest().getAvatarURLs(profiles.compactMap(\.avatarPath))) ?? [:]
  }
}

import Combine
import Foundation

class ShelterDogsState: ObservableObject
{
  @Published var shelter = Shelter()
  @Published var dogs: [Dog] = []
  @Published var text = ""
  @Published var filters = DogFilters()
  
  
  // MARK: - Others
  var visibleDogs: [Dog] { filters.apply(to: dogs, text: text) }
}

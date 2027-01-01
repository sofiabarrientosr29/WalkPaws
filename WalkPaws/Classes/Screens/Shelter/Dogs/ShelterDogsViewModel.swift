import Combine
import Foundation

class ShelterDogsViewModel: BaseViewModel
{
  @Published var state = ShelterDogsState()
  
  
  // MARK: - Init
  init(shelter: Shelter, dogs: [Dog])
  {
    super.init()
    state.shelter = shelter
    state.dogs = dogs
  }
  
  
  // MARK: - Methods
  /// Si falla, se quedan los que ya se veían.
  func load() async
  {
    if let dogs = try? await DogRequest().getDogs(shelterId: state.shelter.id) { state.dogs = dogs }
  }
  
  func open(_ dog: Dog)
  {
    openDog(dog, state.shelter)
  }
}

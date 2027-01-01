import Foundation

/// Edad del perro por etapas, para filtrar.
enum DogAge: CaseIterable
{
  case puppy
  case young
  case adult
  case senior
  
  
  // MARK: - Init
  static func from(years: Int) -> DogAge
  {
    switch years
    {
    case ..<1: .puppy
    case 1...3: .young
    case 4...7: .adult
    default: .senior
    }
  }
  
  
  // MARK: - Texts
  var title: LocalizedStringResource
  {
    switch self
    {
    case .puppy: .agePuppy
    case .young: .ageYoung
    case .adult: .ageAdult
    case .senior: .ageSenior
    }
  }
}

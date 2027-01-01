import Foundation

/// Qué perros enseñar según sus reseñas.
enum DogReviewFilter: CaseIterable
{
  case topRated
  case withReviews
  case withoutReviews
  
  
  // MARK: - Texts
  var title: LocalizedStringResource
  {
    switch self
    {
    case .topRated: .topRated
    case .withReviews: .withReviews
    case .withoutReviews: .noReviews
    }
  }
}

import CoreLocation
import Foundation

struct Shelter: Identifiable
{
  var id = UUID()
  var profileId = UUID()
  var name = ""
  var description: String?
  var address = ""
  var city = ""
  var latitude: Double?
  var longitude: Double?
  var profileImageUrl: String?
  var bannerImageUrl: String?
  var phone: String?
  var dogsCount: Int?
  var createdAt: Date?
  
  // Se calculan en la app, no son columnas de la tabla.
  var averageRating: Double?
  var reviewsCount: Int?
  var isFollowing: Bool?
  
  
  // MARK: - Mapping
  static func mapping(_ params: Params) -> Shelter
  {
    var shelter = Shelter()
    
    shelter.id = UUID(params["id"] as? String) ?? shelter.id
    shelter.profileId = UUID(params["profile_id"] as? String) ?? shelter.profileId
    shelter.name = params["name"] as? String ?? ""
    shelter.description = params["description"] as? String
    shelter.address = params["address"] as? String ?? ""
    shelter.city = params["city"] as? String ?? ""
    shelter.latitude = params["latitude"] as? Double
    shelter.longitude = params["longitude"] as? Double
    shelter.profileImageUrl = params["profile_image_url"] as? String
    shelter.bannerImageUrl = params["banner_image_url"] as? String
    shelter.phone = params["phone"] as? String
    shelter.dogsCount = params["dogs_count"] as? Int
    shelter.createdAt = (params["created_at"] as? String)?.toDate()
    
    return shelter
  }
  
  static func mappingArray(_ params: [Params]) -> [Shelter]
  {
    params.map { Shelter.mapping($0) }
  }
  
  
  // MARK: - Others
  var photoURL: URL? { profileImageUrl.flatMap(URL.init(string:)) }
  /// Su portada o, si no tiene, la foto de perfil.
  var coverURL: URL? { (bannerImageUrl ?? profileImageUrl).flatMap(URL.init(string:)) }
  
  var directionsURL: URL?
  {
    var components = URLComponents(string: Urls.maps)
    components?.queryItems = [URLQueryItem(name: "daddr", value: "\(address), \(city)")]
    return components?.url
  }
  
  var phoneURL: URL?
  {
    guard let phone = phone?.filter({ $0.isNumber || $0 == "+" }), !phone.isEmpty else { return nil }
    return URL(string: "tel:\(phone)")
  }
  
  var coordinate: CLLocationCoordinate2D?
  {
    guard let latitude, let longitude else { return nil }
    return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
  }
}

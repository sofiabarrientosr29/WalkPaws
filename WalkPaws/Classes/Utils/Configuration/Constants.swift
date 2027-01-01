import Foundation

enum Constants
{
  /// Metros al refugio para empezar y terminar un paseo. Los mismos que comprueba Supabase.
  static let walkRadius = 200.0
  /// Un paseo sin terminar deja de contar a las 6 horas, igual que en Supabase.
  static let walkExpiration: TimeInterval = 6 * 3600
  static let maxWalkPoints = 100
  
  /// Con cuántos días de antelación se puede proponer una visita, igual que en Supabase.
  static let maxVisitDays = 60
  /// Hora a la que se recuerda la visita del día siguiente.
  static let reminderHour = 18
  
  /// Foto redonda de los perfiles.
  static let profilePhotoSize = 108.0
  
  static let maxDogPhotos = 8
  /// Perros que se ven en la ficha de un refugio antes de "Ver todos".
  static let shelterDogsPreview = 4
  static let maxPostMedia = 10
  static let maxPostVideos = 3
  
  /// Fotos y vídeos que se mandan de una vez en un chat.
  static let maxChatMedia = 5
  /// Mensajes que se pueden mandar antes de que acepten la conversación, igual que en Supabase.
  static let maxPendingMessages = 3
}

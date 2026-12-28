import Foundation
import UserNotifications

/// Avisos del iPhone para el día antes de cada visita confirmada. No necesitan servidor.
enum VisitReminders
{
    private static let hour = 18
    private static var center: UNUserNotificationCenter { .current() }
    
    static func canAsk() async -> Bool { await center.notificationSettings().authorizationStatus == .notDetermined }
    
    static func ask(for visits: [Visit]) async
    {
        _ = try? await center.requestAuthorization(options: [.alert, .sound])
        await update(visits)
    }
    
    /// Se rehacen todos: así desaparecen los de visitas canceladas.
    static func update(_ visits: [Visit]) async
    {
        guard await center.notificationSettings().authorizationStatus == .authorized else { return }
        clear()
        
        let calendar = Calendar.current
        
        for visit in visits where visit.status == .accepted
        {
            guard let eve = calendar.date(byAdding: .day, value: -1, to: visit.starts_at),
                  let date = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: eve),
                  date > .now else { continue }
            
            let content = UNMutableNotificationContent()
            content.title = tr("Recuerda: mañana tienes paseo")
            content.body = "\(visit.shelter?.name ?? tr("Refugio")) · \(visit.hoursText)"
            content.sound = .default
            
            let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: date)
            try? await center.add(UNNotificationRequest(identifier: visit.id.uuidString, content: content, trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)))
        }
    }
    
    /// Al cerrar sesión, para que no lleguen los de otra cuenta.
    static func clear() { center.removeAllPendingNotificationRequests() }
}

import Foundation

extension Date
{
    var hourText: String { formatted(.dateTime.hour().minute().locale(LanguageManager.shared.locale)) }
}

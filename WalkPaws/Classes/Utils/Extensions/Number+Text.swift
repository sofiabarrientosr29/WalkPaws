import Foundation

extension TimeInterval
{
    /// "45 s", "32 min" o "1 h 05 min".
    var durationText: String
    {
        let seconds = Int(self), minutes = seconds / 60
        
        if seconds < 60 { return "\(seconds) s" }
        if minutes < 60 { return "\(minutes) min" }
        return "\(minutes / 60) h \(String(format: "%02d", minutes % 60)) min"
    }
}

extension Double
{
    /// "350 m" o "1,2 km".
    var distanceText: String
    {
        self < 1000
            ? "\(Int(self)) m"
            : "\((self / 1000).formatted(.number.precision(.fractionLength(1)).locale(LanguageManager.shared.locale))) km"
    }
}

extension Int
{
    /// "120 €", sin decimales.
    var euros: String { formatted(.currency(code: "EUR").precision(.fractionLength(0)).locale(LanguageManager.shared.locale)) }
    
    /// "1 punto" o "25 puntos".
    var pointsText: String { tr(self == 1 ? .onePoint : .pointsText(formatted(.number.locale(LanguageManager.shared.locale)))) }
}

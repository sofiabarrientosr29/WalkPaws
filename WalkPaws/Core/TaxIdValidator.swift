import Foundation

/// Comprueba el CIF: una letra, siete números y un control que se calcula con ellos.
nonisolated enum TaxIdValidator
{
    static func isValid(_ text: String) -> Bool
    {
        let characters = Array(text)
        guard characters.count == 9, "ABCDEFGHJNPQRSUVW".contains(characters[0]) else { return false }
        
        let digits = characters[1...7].compactMap { "0123456789".contains($0) ? $0.wholeNumberValue : nil }
        guard digits.count == 7 else { return false }
        
        // Las posiciones impares se multiplican por dos y se suman sus cifras.
        let sum = digits.enumerated().reduce(0)
        {
            guard $1.offset.isMultiple(of: 2) else { return $0 + $1.element }
            let double = $1.element * 2
            return $0 + double / 10 + double % 10
        }
        
        let control = (10 - sum % 10) % 10
        return characters[8] == Character("\(control)") || characters[8] == Array("JABCDEFGHI")[control]
    }
}

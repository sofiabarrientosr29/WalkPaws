import SwiftUI

struct StarsRow: View
{
    let rating: Int
    
    var body: some View
    {
        let stars = min(max(rating, 0), 5)
        
        Text(String(repeating: "★", count: stars) + String(repeating: "☆", count: 5 - stars))
            .foregroundStyle(Colors.orange)
            .accessibilityLabel("\(stars) de 5 estrellas")
    }
}

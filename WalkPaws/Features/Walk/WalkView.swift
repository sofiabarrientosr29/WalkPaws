import SwiftUI

/// Sección Pasear: elegir refugio, paseo en curso o resumen al terminar.
struct WalkView: View
{
    @Binding var isScrolled: Bool
    
    @Environment(WalkSession.self) private var session
    
    var body: some View
    {
        @Bindable var session = session
        
        Group
        {
            if let summary = session.summary { WalkSummaryView(summary: summary) { session.summary = nil } }
            else if let walk = session.active { ActiveWalkView(walk: walk) }
            else { WalkStartView(isScrolled: $isScrolled) }
        }
        .appAlert($session.alert)
    }
}

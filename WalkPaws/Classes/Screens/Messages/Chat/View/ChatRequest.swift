import SwiftUI

/// Pregunta si se quiere hablar con quien acaba de escribir.
struct ChatRequest: View
{
    let name: String
    let isAnswering: Bool
    let onAnswer: (Bool) -> Void
    
    var body: some View
    {
        VStack(spacing: 12)
        {
            VStack(spacing: 4)
            {
                Text(.acceptChatQuestion(name)).style(Styles.cellTitle)
                Text(.acceptChatInfo).style(Styles.detail2)
            }
            .multilineTextAlignment(.center)
            
            HStack(spacing: 14)
            {
                ProfileButton(title: .decline, isLoading: isAnswering) { onAnswer(false) }
                ProfileButton(title: .accept, icon: .icnCheck, isFilled: true, isLoading: isAnswering) { onAnswer(true) }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
        .background { Colors.softYellow.ignoresSafeArea(edges: .bottom) }
        .overlay(alignment: .top) { Colors.leaf.frame(height: 1) }
    }
}

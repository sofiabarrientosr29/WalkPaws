import SwiftUI

struct SplashView: View
{
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isShown = false
    
    var body: some View
    {
        VStack(spacing: 6)
        {
            DoodleArt(.dogSit).frame(height: 210)
            Text("WalkPaws").font(Fonts.hand(44)).foregroundStyle(Colors.darkGreen)
        }
        .scaleEffect(isShown || reduceMotion ? 1 : 0.8)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Colors.beis)
        .onAppear { withAnimation(.spring(duration: 0.6, bounce: 0.45)) { isShown = true } }
    }
}

#Preview { SplashView() }

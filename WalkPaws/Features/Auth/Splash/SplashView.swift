import SwiftUI

struct SplashView: View
{
    var body: some View
    {
        GeometryReader
        {
            proxy in
            Image("logo")
                .resizable()
                .scaledToFit()
                .frame(height: proxy.size.height * 0.25)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .ignoresSafeArea()
        .background { AuthBackground() }
        .accessibilityLabel("WalkPaws")
    }
}

#Preview { SplashView() }

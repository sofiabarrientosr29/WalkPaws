import SwiftUI

struct SplashScreen: View
{
  @StateObject var viewModel = SplashViewModel()
  
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  
  
  // MARK: - Body
  var body: some View
  {
    BaseScreen(viewModel.uiState)
    {
      SplashView(state: viewModel.state)
    }
    .task { await viewModel.onAppear(isStill: reduceMotion) }
  }
}


struct SplashView: View
{
  @ObservedObject var state: SplashState
  
  
  // MARK: - Body
  var body: some View
  {
    VStack(spacing: 14)
    {
      DogLogo(face: state.face).frame(width: 250)
      Text(verbatim: "WalkPaws").style(Styles.title1.size(44))
    }
    .scaleEffect(state.isShown ? 1 : 0.8)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Colors.beis)
  }
}


// MARK: - Preview
#Preview { SplashView(state: SplashState()) }

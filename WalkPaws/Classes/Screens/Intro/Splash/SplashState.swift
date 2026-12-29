import Combine

class SplashState: ObservableObject
{
    @Published var face = DogLogo.Face.asleep
    @Published var isShown = false
}

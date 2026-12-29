import Combine

class ApplicationState: ObservableObject
{
    @Published var application: ShelterApplication?
    @Published var hasLoaded = false
    @Published var hasError = false
    @Published var isWorking = false
}

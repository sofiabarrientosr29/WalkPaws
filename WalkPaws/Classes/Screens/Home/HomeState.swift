import Combine
import Foundation

@MainActor
class HomeState: ObservableObject
{
    @Published var firstName: String?
    @Published var dogs: [Dog] = []
    @Published var operationDogs: [Dog] = []
    @Published var walks: [Walk] = []
    @Published var points = 0
    @Published var hasLoaded = false
    @Published var hasError = false
    
    let manager = WalkManager.shared
}

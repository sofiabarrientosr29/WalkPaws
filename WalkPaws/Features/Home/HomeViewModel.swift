import Foundation
import Observation

@Observable
final class HomeViewModel
{
    private(set) var firstName: String?
    private(set) var dogs: [Dog] = []
    private(set) var operationDogs: [Dog] = []
    private(set) var walks: [Walk] = []
    private(set) var hasLoaded = false
    private(set) var hasError = false
    
    private(set) var points = 0
    
    func load() async
    {
        async let profile = try? ProfileRequest.shared.getMyProfile()
        async let points = try? PointsRequest.shared.getBalance()
        async let walks = try? WalkRequest.shared.getCompletedWalks()
        async let dogs = try? DogRequest.shared.getWaitingDogs()
        async let operations = try? DogRequest.shared.getOperationDogs()
        
        let result = await (profile, walks, dogs, points)
        guard !Task.isCancelled else { return }
        
        if let name = result.0?.first_name { firstName = name }
        if let list = result.1 { self.walks = list }
        if let balance = result.3 { self.points = balance }
        if let list = result.2 { self.dogs = list }
        if let list = await operations { operationDogs = list }
        
        hasError = result.2 == nil
        hasLoaded = true
    }
}

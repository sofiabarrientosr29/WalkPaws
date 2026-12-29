import Combine
import Foundation

class DonatePointsState: ObservableObject
{
    @Published var dog = Dog()
    @Published var balance: Int?
    @Published var points = 1
    @Published var hasError = false
    @Published var isSending = false
    @Published var donated: Int?
}

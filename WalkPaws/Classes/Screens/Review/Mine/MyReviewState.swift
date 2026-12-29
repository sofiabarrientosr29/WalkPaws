import Combine

class MyReviewState: ObservableObject
{
    @Published var dog = Dog()
    @Published var review: Review?
    @Published var hasLoaded = false
}

import Combine
import Foundation

class WalkPickerViewModel: BaseViewModel
{
    @Published var state = WalkPickerState()
    
    let request = WalkRequest()
    private let onSelect: (Walk) -> Void
    
    
    // MARK: - Init
    init(onSelect: @escaping (Walk) -> Void)
    {
        self.onSelect = onSelect
        super.init()
    }
    
    
    // MARK: - Methods
    func load() async
    {
        state.isLoading = true
        
        do
        {
            state.walks = try await request.getCompletedWalks()
            state.hasError = false
        }
        catch
        {
            guard !Task.isCancelled else { return }
            state.hasError = true
        }
        
        state.isLoading = false
    }
    
    func select(_ walk: Walk)
    {
        onSelect(walk)
        pop()
    }
}

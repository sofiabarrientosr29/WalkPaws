import Combine
import Foundation

class VisitEditorViewModel: BaseViewModel
{
    @Published var state = VisitEditorState()
    
    let request = VisitRequest()
    /// De qué refugio son los perros cargados.
    private var dogsShelterId: UUID?
    
    
    // MARK: - Init
    init(day: Date = .now, shelter: Shelter? = nil)
    {
        super.init()
        
        let calendar = Calendar.current
        var day = max(calendar.startOfDay(for: day), calendar.startOfDay(for: .now))
        
        // Si hoy ya es tarde, se empieza por mañana.
        if VisitEditorState.starts(on: day).isEmpty { day = calendar.date(byAdding: .day, value: 1, to: day) ?? day }
        
        let starts = VisitEditorState.starts(on: day)
        let start = starts.contains(10 * 60) ? 10 * 60 : starts.first ?? 10 * 60
        
        state.day = day
        state.start = start
        state.end = min(start + 60, VisitEditorState.closing)
        state.shelter = shelter
        state.isShelterFixed = shelter != nil
    }
    
    
    // MARK: - Methods
    private func select(_ newShelter: Shelter)
    {
        guard newShelter.id != state.shelter?.id else { return }
        
        state.shelter = newShelter
        state.dog = nil
        state.dogs = []
    }
    
    func loadDogs() async
    {
        // Al volver del buscador se ejecuta otra vez: sin cambios, se respeta el perro elegido.
        guard let shelter = state.shelter, shelter.id != dogsShelterId else { return }
        
        state.isLoadingDogs = true
        let list = (try? await DogRequest().getDogs(shelterId: shelter.id)) ?? []
        guard !Task.isCancelled else { return }
        
        state.dogs = list.filter { $0.status == .available }
        dogsShelterId = shelter.id
        state.isLoadingDogs = false
    }
    
    func send()
    {
        guard let shelter = state.shelter else
        {
            showAlert(title: .chooseAShelter, text: .whoGetsRequest)
            return
        }
        
        state.isSending = true
        
        Task
        {
            defer { state.isSending = false }
            
            do
            {
                try await request.request(shelterId: shelter.id, dogId: state.dog?.id, from: VisitEditorState.date(state.start, on: state.day), to: VisitEditorState.date(state.end, on: state.day), note: state.note.trimmed)
                await VisitManager.shared.load()
                showAlert(AppAlert(title: .requestSent, message: .seeReplyInCalendar(shelter.name), image: .dogSit, onAccept: { self.pop() }))
            }
            catch
            {
                showError(error, title: .couldntSend)
            }
        }
    }
    
    func pickShelter()
    {
        push(ShelterPickerScreen(onSelect: select))
    }
}

import SwiftUI

/// Proponer a un refugio un día y unas horas para ir a pasear.
struct VisitEditorView: View
{
    @State private var shelter: Shelter?
    @State private var dog: Dog?
    @State private var day: Date
    /// En minutos desde las 0:00.
    @State private var start = 10 * 60
    @State private var end = 11 * 60
    @State private var note = ""
    
    @State private var dogs: [Dog] = []
    @State private var isLoadingDogs = false
    /// De qué refugio son los perros cargados.
    @State private var dogsShelterId: UUID?
    @State private var isSending = false
    @State private var alert: AppAlert?
    
    @Environment(VisitStore.self) private var store
    @Environment(Router.self) private var router
    @Environment(\.dismiss) private var dismiss
    
    private let fixedShelter: Bool
    private static let opening = 8 * 60, closing = 21 * 60
    
    init(day: Date = .now, shelter: Shelter? = nil)
    {
        let calendar = Calendar.current
        var day = max(calendar.startOfDay(for: day), calendar.startOfDay(for: .now))
        
        // Si hoy ya es tarde, se empieza por mañana.
        if Self.starts(on: day).isEmpty { day = calendar.date(byAdding: .day, value: 1, to: day) ?? day }
        
        let starts = Self.starts(on: day)
        let start = starts.contains(10 * 60) ? 10 * 60 : starts.first ?? 10 * 60
        
        _day = State(initialValue: day)
        _start = State(initialValue: start)
        _end = State(initialValue: min(start + 60, Self.closing))
        _shelter = State(initialValue: shelter)
        fixedShelter = shelter != nil
    }
    
    /// Cada media hora, sin las que ya han pasado.
    private static func starts(on day: Date) -> [Int]
    {
        stride(from: opening, through: closing - 30, by: 30).filter { date($0, on: day) > .now }
    }
    
    private static func date(_ minutes: Int, on day: Date) -> Date
    {
        Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: day) ?? day
    }
    
    private var ends: [Int] { Array(stride(from: start + 30, through: min(start + 240, Self.closing), by: 30)) }
    
    private var days: ClosedRange<Date>
    {
        let today = Calendar.current.startOfDay(for: .now)
        let first = Self.starts(on: today).isEmpty ? Calendar.current.date(byAdding: .day, value: 1, to: today) ?? today : today
        return first...(Calendar.current.date(byAdding: .day, value: VisitRequest.maxDays, to: today) ?? first)
    }
    
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 20)
            {
                Text("Proponer una visita").font(Fonts.hand(28)).foregroundStyle(Colors.darkGreen).accessibilityAddTraits(.isHeader)
                
                FormField(title: tr("Refugio")) { shelterPicker }
                
                if shelter != nil { FormField(title: tr("Perro")) { dogPicker } }
                
                FormField(title: tr("Día"))
                {
                    HStack
                    {
                        Image(systemName: "calendar").font(.system(size: 18, weight: .semibold)).foregroundStyle(Colors.orange)
                        Spacer()
                        DatePicker("Día", selection: $day, in: days, displayedComponents: .date).labelsHidden().tint(Colors.darkGreen)
                    }
                    .padding(.horizontal, 16)
                    .frame(height: 54)
                    .sketchCard(seed: 24)
                }
                
                HStack(spacing: 14)
                {
                    FormField(title: tr("Desde")) { hourPicker(tr("Desde"), Self.starts(on: day), $start) }
                    FormField(title: tr("Hasta")) { hourPicker(tr("Hasta"), ends, $end) }
                }
                
                FormField(title: tr("Mensaje para el refugio (opcional)"))
                {
                    SketchTextArea(placeholder: tr("Es mi primera vez, voy con mi hermana..."), text: $note, limit: 200, lines: 3...6)
                }
                
                PrimaryButton(title: tr("Enviar propuesta"), isLoading: isSending, action: send)
                
                Text("El refugio la verá en su calendario y te responderá. Podrás cancelarla hasta que empiece.")
                    .font(Fonts.Manrope.regular(13))
                    .foregroundStyle(Colors.gray)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .scrollDismissesKeyboard(.interactively)
        .detailScreen()
        .appAlert($alert)
        .task(id: shelter?.id) { await loadDogs() }
        .onChange(of: day)
        {
            let starts = Self.starts(on: day)
            if !starts.contains(start), let first = starts.first { start = first }
        }
        .onChange(of: start) { if !ends.contains(end) { end = min(start + 60, Self.closing) } }
    }
    
    // MARK: - Campos
    @ViewBuilder
    private var shelterPicker: some View
    {
        if fixedShelter { field(shelter?.name ?? "", icon: "house.fill") }
        else
        {
            Button { router.open { ShelterPickerView(onSelect: select) } } label:
            {
                field(shelter?.name ?? tr("Elige un refugio"), icon: "house.fill", trailing: "magnifyingglass")
            }
            .buttonStyle(.plain)
        }
    }
    
    @ViewBuilder
    private var dogPicker: some View
    {
        if isLoadingDogs { field("", icon: "pawprint.fill").overlay { ProgressView().tint(Colors.darkGreen) } }
        else
        {
            Menu
            {
                Button("El que elija el refugio") { dog = nil }
                ForEach(dogs) { item in Button { dog = item } label: { Text(verbatim: "\(item.name), \(item.breed)") } }
            }
            label: { field(dog?.name ?? tr("El que elija el refugio"), icon: "pawprint.fill", trailing: "chevron.down") }
        }
    }
    
    private func hourPicker(_ title: String, _ options: [Int], _ selection: Binding<Int>) -> some View
    {
        Menu
        {
            Picker(title, selection: selection) { ForEach(options, id: \.self) { Text(verbatim: Self.date($0, on: day).hourText).tag($0) } }
        }
        label: { field(Self.date(selection.wrappedValue, on: day).hourText, icon: "clock", trailing: "chevron.down") }
        .accessibilityLabel(title)
        .accessibilityValue(Self.date(selection.wrappedValue, on: day).hourText)
    }
    
    private func field(_ text: String, icon: String, trailing: String? = nil) -> some View
    {
        HStack(spacing: 10)
        {
            Image(systemName: icon).font(.system(size: 17, weight: .semibold)).foregroundStyle(Colors.orange).frame(width: 22)
            Text(text).font(Fonts.Manrope.bold(16)).foregroundStyle(Colors.darkGreen).lineLimit(1)
            Spacer(minLength: 0)
            if let trailing { Image(systemName: trailing).font(.system(size: 13, weight: .bold)).foregroundStyle(Colors.darkGreen) }
        }
        .padding(.horizontal, 16)
        .frame(height: 54)
        .sketchCard(seed: UInt64(icon.count + 20))
        .contentShape(.rect)
    }
    
    // MARK: - Requests
    private func select(_ newShelter: Shelter)
    {
        guard newShelter.id != shelter?.id else { return }
        
        shelter = newShelter
        dog = nil
        dogs = []
    }
    
    private func loadDogs() async
    {
        // Al volver del buscador se ejecuta otra vez: sin cambios, se respeta el perro elegido.
        guard let shelter, shelter.id != dogsShelterId else { return }
        
        isLoadingDogs = true
        let list = (try? await DogRequest.shared.getDogs(shelterId: shelter.id)) ?? []
        guard !Task.isCancelled else { return }
        
        dogs = list.filter { $0.status == .available }
        dogsShelterId = shelter.id
        isLoadingDogs = false
    }
    
    private func send()
    {
        guard let shelter else
        {
            alert = AppAlert(title: tr("Elige un refugio"), message: tr("Así sabremos a quién enviar tu propuesta."))
            return
        }
        
        isSending = true
        
        Task
        {
            defer { isSending = false }
            
            do
            {
                try await VisitRequest.shared.request(shelterId: shelter.id, dogId: dog?.id, from: Self.date(start, on: day), to: Self.date(end, on: day), note: note.trimmed)
                await store.load()
                alert = AppAlert(title: tr("¡Propuesta enviada!"), message: tr("Verás la respuesta de \(shelter.name) en tu calendario."), image: .dogSit, onAccept: { dismiss() })
            }
            catch
            {
                print("ERROR REQUEST VISIT:", error)
                alert = AppAlert(title: tr("No se pudo enviar"), message: VisitRequest.message(for: error))
            }
        }
    }
}

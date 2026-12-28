import SwiftUI

/// Historial de paseos con filtros, para elegir de cuál se publica.
struct WalkPickerView: View
{
    private enum Period: CaseIterable
    {
        case all, week, month, year
        
        var title: String
        {
            switch self
            {
            case .all: tr("Cualquier fecha")
            case .week: tr("Última semana")
            case .month: tr("Último mes")
            case .year: tr("Último año")
            }
        }
        
        var start: Date?
        {
            switch self
            {
            case .all: nil
            case .week: Calendar.current.date(byAdding: .day, value: -7, to: .now)
            case .month: Calendar.current.date(byAdding: .month, value: -1, to: .now)
            case .year: Calendar.current.date(byAdding: .year, value: -1, to: .now)
            }
        }
    }
    
    let onSelect: (Walk) -> Void
    
    @State private var walks: [Walk] = []
    @State private var isLoading = true
    @State private var hasError = false
    @State private var text = ""
    @State private var dog: String?
    @State private var shelter: String?
    @State private var period: Period = .all
    
    @Environment(\.dismiss) private var dismiss
    
    private var results: [Walk]
    {
        let search = text.trimmed
        let start = period.start
        
        return walks.filter
        {
            walk in
            (dog == nil || walk.dog?.name == dog)
                && (shelter == nil || walk.shelter?.name == shelter)
                && (start.map { walk.started_at >= $0 } ?? true)
                && (search.isEmpty || [walk.dog?.name, walk.dog?.breed, walk.shelter?.name].contains { $0?.localizedStandardContains(search) == true })
        }
    }
    
    var body: some View
    {
        ScrollView
        {
            LazyVStack(spacing: 14)
            {
                Text("Elige un paseo")
                    .font(Fonts.hand(28))
                    .foregroundStyle(Colors.darkGreen)
                    .accessibilityAddTraits(.isHeader)
                
                if !walks.isEmpty
                {
                    SearchField(placeholder: tr("Busca un perro o refugio"), text: $text)
                    filters
                }
                
                content
            }
            .padding(20)
            .padding(.top, 10)
        }
        .scrollDismissesKeyboard(.interactively)
        .detailScreen()
        .task { await load() }
    }
    
    private var filters: some View
    {
        ScrollView(.horizontal, showsIndicators: false)
        {
            HStack(spacing: 10)
            {
                menu(tr("Perro"), options: names(\.dog?.name), selection: $dog)
                menu(tr("Refugio"), options: names(\.shelter?.name), selection: $shelter)
                
                Menu
                {
                    Picker("Fecha", selection: $period) { ForEach(Period.allCases, id: \.self) { Text($0.title).tag($0) } }
                }
                label: { SketchChip(title: period == .all ? tr("Fecha") : period.title, icon: "chevron.down", isOn: period != .all) }
            }
            .padding(.vertical, 2)
        }
        .scrollClipDisabled()
    }
    
    private func menu(_ title: String, options: [String], selection: Binding<String?>) -> some View
    {
        Menu
        {
            Picker(title, selection: selection)
            {
                Text("Todos").tag(String?.none)
                ForEach(options, id: \.self) { Text($0).tag(String?.some($0)) }
            }
        }
        label: { SketchChip(title: selection.wrappedValue ?? title, icon: "chevron.down", isOn: selection.wrappedValue != nil) }
    }
    
    private func names(_ name: KeyPath<Walk, String?>) -> [String]
    {
        Set(walks.compactMap { $0[keyPath: name] }).sorted()
    }
    
    @ViewBuilder
    private var content: some View
    {
        if isLoading
        {
            ProgressView().tint(Colors.darkGreen).padding(.top, 60)
        }
        else if hasError
        {
            DoodleMessage(image: .dogSearch, title: tr("No se pudo cargar"), message: tr("Revisa tu conexión."))
            PrimaryButton(title: tr("Reintentar")) { Task { await load() } }
        }
        else if walks.isEmpty
        {
            DoodleMessage(image: .dogWalk, title: tr("Tu primer paseo te espera"), message: tr("Cuando termines un paseo podrás publicarlo desde aquí."))
        }
        else if results.isEmpty
        {
            DoodleMessage(image: .dogSearch, title: tr("Sin resultados"), message: tr("Prueba con otros filtros."))
        }
        
        ForEach(results)
        {
            walk in
            Button
            {
                onSelect(walk)
                dismiss()
            }
            label: { WalkRow(walk: walk) }
            .buttonStyle(.plain)
        }
    }
    
    private func load() async
    {
        isLoading = true
        
        do
        {
            walks = try await WalkRequest.shared.getCompletedWalks()
            hasError = false
        }
        catch
        {
            guard !Task.isCancelled else { return }
            print("ERROR LOAD WALKS:", error)
            hasError = true
        }
        
        isLoading = false
    }
}

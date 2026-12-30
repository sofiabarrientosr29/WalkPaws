import SwiftUI

/// Proponer a un refugio un día y unas horas para ir a pasear.
struct VisitEditorScreen: View
{
    @StateObject var viewModel: VisitEditorViewModel
    
    
    // MARK: - Init
    init(day: Date = .now, shelter: Shelter? = nil)
    {
        _viewModel = StateObject(wrappedValue: VisitEditorViewModel(day: day, shelter: shelter))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            VisitEditorView(
                state: viewModel.state,
                onShelter: viewModel.pickShelter,
                onLoadDogs: viewModel.loadDogs,
                onSend: viewModel.send
            )
        }
    }
}


struct VisitEditorView: View
{
    @ObservedObject var state: VisitEditorState
    var onShelter: () -> Void = {}
    var onLoadDogs: () async -> Void = {}
    var onSend: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 20)
            {
                Text(.requestAVisit).style(Styles.title3).accessibilityAddTraits(.isHeader)
                
                FormField(title: .shelter) { shelterPicker }
                
                if state.shelter != nil { FormField(title: .dog) { dogPicker } }
                
                FormField(title: .day)
                {
                    HStack
                    {
                        Image(.icnCalendar).iconSize(23).foregroundStyle(Colors.orange)
                        Spacer()
                        DatePicker(.day, selection: $state.day, in: state.days, displayedComponents: .date).labelsHidden().tint(Colors.darkGreen)
                    }
                    .padding(.horizontal, 16)
                    .frame(height: 54)
                    .sketchCard(seed: 24)
                }
                
                HStack(spacing: 14)
                {
                    FormField(title: .fromTime) { hourPicker(.fromTime, VisitEditorState.starts(on: state.day), $state.start) }
                    FormField(title: .toTime) { hourPicker(.toTime, state.ends, $state.end) }
                }
                
                FormField(title: .messageForShelter)
                {
                    SketchTextArea(placeholder: .visitMessageExample, text: $state.note, limit: 200, lines: 3...6)
                }
                
                PrimaryButton(title: .sendProposal, isLoading: state.isSending, action: onSend)
                
                Text(.visitRequestInfo)
                    .style(Styles.note)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .scrollDismissesKeyboard(.interactively)
        .detailScreen()
        .task(id: state.shelter?.id) { await onLoadDogs() }
        .onChange(of: state.day)
        {
            let starts = VisitEditorState.starts(on: state.day)
            if !starts.contains(state.start), let first = starts.first { state.start = first }
        }
        .onChange(of: state.start) { if !state.ends.contains(state.end) { state.end = min(state.start + 60, VisitEditorState.closing) } }
    }
    
    // MARK: - Campos
    @ViewBuilder
    private var shelterPicker: some View
    {
        if state.isShelterFixed { field(state.shelter?.name ?? "", icon: .icnHouse) }
        else
        {
            Button(action: onShelter)
            {
                field(state.shelter?.name ?? tr(.chooseAShelter), icon: .icnHouse, trailing: .icnMagnifier)
            }
            .buttonStyle(.plain)
        }
    }
    
    @ViewBuilder
    private var dogPicker: some View
    {
        if state.isLoadingDogs { field("", icon: .icnPawFill).overlay { ProgressView().tint(Colors.darkGreen) } }
        else
        {
            Menu
            {
                Button(.whicheverTheShelterPicks) { state.dog = nil }
                ForEach(state.dogs) { item in Button { state.dog = item } label: { Text(verbatim: "\(item.name), \(item.breed)") } }
            }
            label: { field(state.dog?.name ?? tr(.whicheverTheShelterPicks), icon: .icnPawFill, trailing: .icnChevronDown) }
        }
    }
    
    private func hourPicker(_ title: LocalizedStringResource, _ options: [Int], _ selection: Binding<Int>) -> some View
    {
        Menu
        {
            Picker(title, selection: selection) { ForEach(options, id: \.self) { Text(verbatim: VisitEditorState.date($0, on: state.day).hourText).tag($0) } }
        }
        label: { field(VisitEditorState.date(selection.wrappedValue, on: state.day).hourText, icon: .icnClock, trailing: .icnChevronDown) }
        .accessibilityLabel(title)
        .accessibilityValue(VisitEditorState.date(selection.wrappedValue, on: state.day).hourText)
    }
    
    private func field(_ text: String, icon: ImageResource, trailing: ImageResource? = nil) -> some View
    {
        HStack(spacing: 10)
        {
            Image(icon).iconSize(22).foregroundStyle(Colors.orange).frame(width: 22)
            Text(text).style(Styles.value).lineLimit(1)
            Spacer(minLength: 0)
            if let trailing { Image(trailing).iconSize(17).foregroundStyle(Colors.darkGreen) }
        }
        .padding(.horizontal, 16)
        .frame(height: 54)
        .sketchCard(seed: UInt64(text.count + 20))
        .contentShape(.rect)
    }
}


// MARK: - Preview
#Preview { VisitEditorView(state: VisitEditorState()) }

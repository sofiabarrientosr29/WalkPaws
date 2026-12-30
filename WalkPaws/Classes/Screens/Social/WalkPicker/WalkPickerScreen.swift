import SwiftUI

/// Historial de paseos con filtros, para elegir de cuál se publica.
struct WalkPickerScreen: View
{
    @StateObject var viewModel: WalkPickerViewModel
    
    
    // MARK: - Init
    init(onSelect: @escaping (Walk) -> Void)
    {
        _viewModel = StateObject(wrappedValue: WalkPickerViewModel(onSelect: onSelect))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            WalkPickerView(
                state: viewModel.state,
                onSelect: viewModel.select,
                onRetry: viewModel.load
            )
        }
        .task { await viewModel.load() }
    }
}


struct WalkPickerView: View
{
    @ObservedObject var state: WalkPickerState
    var onSelect: (Walk) -> Void = { _ in }
    var onRetry: () async -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            LazyVStack(spacing: 14)
            {
                Text(.chooseAWalk)
                    .style(Styles.title3)
                    .accessibilityAddTraits(.isHeader)
                
                if !state.walks.isEmpty
                {
                    SearchField(placeholder: .searchDogOrShelter, text: $state.text)
                    filters
                }
                
                content
            }
            .padding(20)
            .padding(.top, 10)
        }
        .scrollDismissesKeyboard(.interactively)
        .detailScreen()
    }
    
    private var filters: some View
    {
        ScrollView(.horizontal, showsIndicators: false)
        {
            HStack(spacing: 10)
            {
                menu(.dog, options: state.names(\.dog?.name), selection: $state.dog)
                menu(.shelter, options: state.names(\.shelter?.name), selection: $state.shelter)
                
                Menu
                {
                    Picker(.date, selection: $state.period) { ForEach(WalkPeriod.allCases, id: \.self) { Text($0.title).tag($0) } }
                }
                label: { SketchChip(title: state.period == .all ? .date : state.period.title, icon: .icnChevronDown, isOn: state.period != .all) }
            }
            .padding(.vertical, 2)
        }
        .scrollClipDisabled()
    }
    
    private func menu(_ title: LocalizedStringResource, options: [String], selection: Binding<String?>) -> some View
    {
        Menu
        {
            Picker(title, selection: selection)
            {
                Text(.all).tag(String?.none)
                ForEach(options, id: \.self) { Text($0).tag(String?.some($0)) }
            }
        }
        label: { SketchChip(title: selection.wrappedValue.map { .text($0) } ?? title, icon: .icnChevronDown, isOn: selection.wrappedValue != nil) }
    }
    
    @ViewBuilder
    private var content: some View
    {
        if state.isLoading
        {
            ProgressView().tint(Colors.darkGreen).padding(.top, 60)
        }
        else if state.hasError
        {
            DoodleMessage(image: .dogSearch, title: .couldntLoad, message: .checkYourConnection)
            PrimaryButton(title: .tryAgain) { Task { await onRetry() } }
        }
        else if state.walks.isEmpty
        {
            DoodleMessage(image: .dogWalk, title: .firstWalkWaiting, message: .postAfterWalk)
        }
        else if state.results.isEmpty
        {
            DoodleMessage(image: .dogSearch, title: .noResults, message: .tryOtherFilters)
        }
        
        ForEach(state.results)
        {
            walk in
            Button { onSelect(walk) }
            label: { WalkRow(walk: walk) }
            .buttonStyle(.plain)
        }
    }
}


// MARK: - Preview
#Preview { WalkPickerView(state: WalkPickerState()) }

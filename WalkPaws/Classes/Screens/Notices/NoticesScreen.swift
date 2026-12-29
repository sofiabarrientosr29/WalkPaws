import SwiftUI
import UserNotifications

/// Todos los avisos de la cuenta, primero los que no se han leído.
struct NoticesScreen: View
{
    @StateObject var viewModel = NoticesViewModel()
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            NoticesView(
                state: viewModel.state,
                onNotice: viewModel.open,
                onRefresh: viewModel.load,
                onPermission: viewModel.askPermission
            )
        }
        .task { await viewModel.onAppear() }
    }
}


struct NoticesView: View
{
    @ObservedObject var state: NoticesState
    var onNotice: (AppNotice) -> Void = { _ in }
    var onRefresh: () async -> Void = {}
    var onPermission: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        let notices = state.store.notices
        let new = notices.filter { state.fresh.contains($0.id) }, old = notices.filter { !state.fresh.contains($0.id) }
        
        ScrollView
        {
            VStack(alignment: .leading, spacing: 20)
            {
                Text(.notifications).style(Styles.title2).accessibilityAddTraits(.isHeader)
                
                if state.canAskPermission { permission }
                
                if !notices.isEmpty
                {
                    if !new.isEmpty { section(.newNotices, new, isNew: true) }
                    if !old.isEmpty { section(.earlier, old, isNew: false) }
                }
                else if state.store.hasLoaded
                {
                    DoodleMessage(image: .dogSit, title: .allQuiet, message: .noticesInfo).frame(maxWidth: .infinity).padding(.top, 30)
                }
                else if state.store.hasError
                {
                    DoodleMessage(image: .dogSearch, title: .couldntLoad, message: .checkConnection).frame(maxWidth: .infinity)
                    PrimaryButton(title: .tryAgain) { Task { await onRefresh() } }
                }
                else { ProgressView().tint(Colors.darkGreen).frame(maxWidth: .infinity, minHeight: 200) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .refreshable { await onRefresh() }
        .detailScreen()
    }
    
    private func section(_ title: LocalizedStringResource, _ notices: [AppNotice], isNew: Bool) -> some View
    {
        DetailSection(title: title) { LazyVStack(spacing: 12) { ForEach(notices) { notice in NoticeRow(notice: notice, isNew: isNew) { onNotice(notice) } } } }
    }
    
    /// Se explica para qué sirve antes de que iOS pida permiso.
    private var permission: some View
    {
        VStack(alignment: .leading, spacing: 12)
        {
            Text(.remindDayBefore).font(Fonts.hand(19)).foregroundStyle(Colors.darkGreen)
            Text(.alertInfo).style(Styles.text3)
            
            PrimaryButton(title: .turnOnAlerts, action: onPermission)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .sketchCard(fill: Colors.softYellow, seed: 52)
    }
}


// MARK: - Preview
#Preview { NoticesView(state: NoticesState()) }

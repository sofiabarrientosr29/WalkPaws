import SwiftUI

/// Conversación con una persona o un refugio.
struct ChatScreen: View
{
    @StateObject var viewModel: ChatViewModel
    
    
    // MARK: - Init
    init(account: Account)
    {
        _viewModel = StateObject(wrappedValue: ChatViewModel(account: account))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            ChatView(
                state: viewModel.state,
                onSend: viewModel.send,
                onMedia: viewModel.sendMedia,
                onAnswer: viewModel.answer,
                onAccount: viewModel.openAccount,
                onPhoto: viewModel.openPhoto,
                onOptions: viewModel.showOptions
            )
        }
        .task { await viewModel.watch() }
    }
}


struct ChatView: View
{
    @ObservedObject var state: ChatState
    var onSend: () -> Void = {}
    var onMedia: () -> Void = {}
    var onAnswer: (Bool) -> Void = { _ in }
    var onAccount: () -> Void = {}
    var onPhoto: (URL) -> Void = { _ in }
    var onOptions: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            VStack(spacing: 8)
            {
                if let messages = state.messages { list(messages) }
                else if state.hasError { DoodleMessage(image: .dogSearch, title: .couldntLoad, message: .checkYourConnection).padding(.top, 40) }
                else { ProgressView().tint(Colors.darkGreen).padding(.top, 120) }
                
                if state.isSendingMedia
                {
                    HStack(spacing: 8)
                    {
                        ProgressView().tint(Colors.darkGreen)
                        Text(.sendingMedia).style(Styles.date)
                    }
                    .frame(maxWidth: .infinity, alignment: .trailing)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .defaultScrollAnchor(state.messages?.isEmpty == false ? .bottom : .top)
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom, spacing: 0)
        {
            if state.needsAnswer { ChatRequest(name: state.account.name, isAnswering: state.isAnswering, onAnswer: onAnswer) }
            else if state.messages != nil { ChatBar(state: state, onSend: onSend, onMedia: onMedia) }
        }
        .detailScreen(center: header.any)
        {
            Button(action: onOptions) { CircleIcon(icon: .icnMore) }
                .buttonStyle(.plain)
                .accessibilityLabel(.moreOptions)
        }
    }
    
    // MARK: - Sections
    private var header: some View
    {
        Button(action: onAccount)
        {
            VStack(spacing: 2)
            {
                UserAvatar(name: state.account.name, url: state.account.avatarURL, size: 46)
                Text(state.account.name).style(Styles.cellTitleSmall).lineLimit(1)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
    
    @ViewBuilder
    private func list(_ messages: [ChatMessage]) -> some View
    {
        if messages.isEmpty { DoodleMessage(image: .dogSit, title: .sayHello, message: state.account.isShelter ? .askTheShelter : .introduceYourself).padding(.top, 40) }
        
        ForEach(Array(messages.enumerated()), id: \.element.id)
        {
            index, message in
            if state.startsDay(index)
            {
                Text(message.createdAt, format: .dateTime.day().month(.wide)).style(Styles.date).padding(.vertical, 6)
            }
            
            ChatBubble(message: message, isMine: message.senderId != state.account.id, mediaURL: message.mediaPath.flatMap { state.mediaURLs[$0] }, onPhoto: onPhoto)
        }
    }
}


// MARK: - Preview
#Preview { ChatView(state: ChatState()) }

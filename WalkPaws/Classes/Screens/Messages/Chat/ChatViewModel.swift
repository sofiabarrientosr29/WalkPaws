import Combine
import PhotosUI
import SwiftUI

class ChatViewModel: BaseViewModel
{
    @Published var state = ChatState()
    
    let request = MessageRequest()
    
    
    // MARK: - Init
    init(account: Account)
    {
        super.init()
        state.account = account
    }
    
    
    // MARK: - Methods
    /// Mientras la conversación está abierta busca mensajes nuevos cada pocos segundos.
    func watch() async
    {
        while !Task.isCancelled
        {
            await load()
            try? await Task.sleep(for: .seconds(4))
        }
    }
    
    private func load() async
    {
        await state.store.load()
        
        do
        {
            guard let conversation = state.conversation else
            {
                if state.store.hasError { state.hasError = state.messages == nil } else { state.messages = [] }
                return
            }
            
            let messages = try await request.getMessages(conversation.id)
            await loadMedia(messages)
            if messages != state.messages { state.messages = messages }
            state.hasError = false
            
            // Hasta que no se acepta, la otra persona no sabe si se ha visto.
            guard conversation.status == .accepted, conversation.unread > 0 else { return }
            try await request.markRead(conversation.id)
            await state.store.load()
        }
        catch
        {
            guard !Task.isCancelled else { return }
            state.hasError = state.messages == nil
        }
    }
    
    /// Solo pide los enlaces que faltan.
    private func loadMedia(_ messages: [ChatMessage]) async
    {
        let paths = messages.compactMap(\.mediaPath).filter { state.mediaURLs[$0] == nil }
        guard !paths.isEmpty, let urls = try? await request.getMediaURLs(paths) else { return }
        state.mediaURLs.merge(urls) { $1 }
    }
    
    // MARK: - Send
    func send()
    {
        let text = state.text.trimmed
        guard !text.isEmpty else { return }
        state.isSending = true
        
        Task
        {
            defer { state.isSending = false }
            
            do
            {
                try await request.send(text, to: state.account.id)
                state.text = ""
                await load()
            }
            catch
            {
                showError(error, title: .couldntSend)
            }
        }
    }
    
    /// Cada foto o vídeo es un mensaje.
    func sendMedia()
    {
        let items = state.pickerItems
        guard !items.isEmpty, let conversation = state.conversation else { return }
        state.pickerItems = []
        state.isSendingMedia = true
        
        Task
        {
            defer { state.isSendingMedia = false }
            var failed = false
            
            do
            {
                for item in items
                {
                    guard let media = await MediaLoader.load(item) else { failed = true; continue }
                    try await request.send(media, conversationId: conversation.id, to: state.account.id)
                    await load()
                }
                
                if failed { showAlert(title: .fileUnavailable, text: .someMediaNotOpened) }
            }
            catch
            {
                showError(error, title: .couldntSend)
            }
        }
    }
    
    // MARK: - Answer
    func answer(_ accept: Bool)
    {
        guard let conversation = state.conversation else { return }
        state.isAnswering = true
        
        Task
        {
            defer { state.isAnswering = false }
            
            do
            {
                try await request.answer(conversation.id, accept: accept)
                await load()
                if !accept { pop() }
            }
            catch
            {
                showError(error, title: .thatDidntWork)
            }
        }
    }
    
    // MARK: - Actions
    func openAccount()
    {
        if let author = state.account.author { openAuthor(author) }
    }
    
    func openPhoto(_ url: URL)
    {
        push(ChatPhotoScreen(url: url))
    }
    
    func showOptions()
    {
        showOptions(state.account, onBlock: pop)
    }
}

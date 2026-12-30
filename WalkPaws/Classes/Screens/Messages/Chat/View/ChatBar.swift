import PhotosUI
import SwiftUI

/// Escribir y, cuando la conversación está aceptada, mandar fotos y vídeos.
struct ChatBar: View
{
    @ObservedObject var state: ChatState
    let onSend: () -> Void
    let onMedia: () -> Void
    
    var body: some View
    {
        VStack(spacing: 0)
        {
            if state.isWaiting
            {
                Text(state.canWrite ? .waitingToAccept(state.account.name) : .waitForAnswer)
                    .style(Styles.detail2)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity)
                    .background { Colors.softYellow.ignoresSafeArea(edges: state.canWrite ? [] : .bottom) }
            }
            
            if state.canWrite
            {
                CommentBar(isSending: state.isSending, text: $state.text, placeholder: .writeAMessage, sendLabel: .sendMessage, limit: 1000, leading: state.conversation?.status == .accepted ? picker.any : nil, onSend: onSend)
            }
        }
        .onChange(of: state.pickerItems) { onMedia() }
    }
    
    private var picker: some View
    {
        PhotosPicker(selection: $state.pickerItems, maxSelectionCount: Constants.maxChatMedia, selectionBehavior: .ordered, matching: .any(of: [.images, .videos]))
        {
            Image(.icnCamera)
                .iconSize(24)
                .foregroundStyle(Colors.darkGreen)
                .frame(width: 46, height: 46)
                .background(Colors.leaf, in: SketchShape(radius: 23, seed: 5))
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .disabled(state.isSendingMedia)
        .opacity(state.isSendingMedia ? 0.5 : 1)
        .accessibilityLabel(.sendPhotoOrVideo)
    }
}

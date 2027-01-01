import SwiftUI

/// Envuelve cada pantalla: enseña sus alertas y la cierra cuando lo pide su ViewModel.
struct BaseScreen<Content: View>: View
{
  @ObservedObject var uiState: UIState
  @ViewBuilder let content: Content
  
  @Environment(\.dismiss) private var dismiss
  
  
  // MARK: - Init
  init(_ uiState: UIState, @ViewBuilder content: () -> Content)
  {
    self.uiState = uiState
    self.content = content()
  }
  
  
  // MARK: - Body
  var body: some View
  {
    content
      .appAlert($uiState.alert)
      .onChange(of: uiState.isClosed) { if uiState.isClosed { dismiss() } }
  }
}


// MARK: - Preview
#Preview { BaseScreen(UIState()) { DoodleMessage(image: .dogSit, title: .messages, message: .checkConnection) } }

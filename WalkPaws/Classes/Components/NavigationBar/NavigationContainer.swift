import SwiftUI

/// Pantalla de partida y las que se abren encima con `push`.
struct NavigationContainer<Content: View>: View
{
  @ViewBuilder let content: Content
  
  @State private var navigation = NavigationManager.shared
  
  
  // MARK: - Body
  var body: some View
  {
    NavigationStack(path: $navigation.path)
    {
      content
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(for: NavigationManager.Screen.self) { $0.view.toolbar(.hidden, for: .navigationBar) }
    }
  }
}


// MARK: - Preview
#Preview { NavigationContainer { DoodleMessage(image: .dogSit, title: .messages, message: .checkConnection) } }

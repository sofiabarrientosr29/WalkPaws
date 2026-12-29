import SwiftUI

/// Envuelve cada sección del refugio: desplazamiento, carga y error.
struct ShelterSectionScreen<Content: View>: View
{
    let viewModel: ShelterSectionViewModel
    @Binding var isScrolled: Bool
    @ViewBuilder let content: Content
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            ScrollView
            {
                Group
                {
                    if ShelterManager.shared.hasLoaded { content }
                    else if ShelterManager.shared.hasError
                    {
                        VStack(spacing: 18)
                        {
                            DoodleMessage(image: .dogSearch, title: .couldntLoad, message: .checkConnection)
                            PrimaryButton(title: .tryAgain) { Task { await viewModel.refresh() } }
                            LogoutButton(action: viewModel.confirmLogout)
                        }
                        .padding(.top, 30)
                    }
                    else { ProgressView().tint(Colors.darkGreen).padding(.top, 90) }
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .refreshable { await viewModel.refresh() }
            .onScrollGeometryChange(for: Bool.self, of: { $0.contentOffset.y > 0 }) { isScrolled = $1 }
        }
    }
}

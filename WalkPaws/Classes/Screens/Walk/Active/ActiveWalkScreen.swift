import MapKit
import SwiftUI

/// Paseo en curso: mapa, recorrido y contadores.
struct ActiveWalkScreen: View
{
    @StateObject var viewModel: ActiveWalkViewModel
    
    
    // MARK: - Init
    init(walk: ActiveWalk)
    {
        _viewModel = StateObject(wrappedValue: ActiveWalkViewModel(walk: walk))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            ActiveWalkView(
                state: viewModel.state,
                onFinish: viewModel.confirmFinish,
                onCancel: viewModel.confirmCancel
            )
        }
    }
}


struct ActiveWalkView: View
{
    @ObservedObject var state: ActiveWalkState
    var onFinish: () -> Void = {}
    var onCancel: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        ActiveWalkMap(state: state)
            .safeAreaInset(edge: .bottom, spacing: 0) { ActiveWalkPanel(state: state, onFinish: onFinish, onCancel: onCancel) }
            .overlay(alignment: .top)
            {
                // Para que la hora y la batería se lean encima del mapa.
                Color.clear
                    .frame(height: 0)
                    .background(LinearGradient(colors: [Colors.beis, Colors.beis.opacity(0.6)], startPoint: .top, endPoint: .bottom), ignoresSafeAreaEdges: .top)
            }
            .overlay(alignment: .topTrailing)
            {
                Button { withAnimation { state.camera = .userLocation(fallback: .automatic) } } label:
                {
                    Image(systemName: "location.fill")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Colors.darkGreen)
                        .frame(width: 46, height: 46)
                        .background(Colors.beis, in: .circle)
                        .overlay { Circle().stroke(Colors.darkGreen, lineWidth: 1.8) }
                }
                .buttonStyle(.plain)
                .padding(16)
                .accessibilityLabel(.centerOnMe)
            }
    }
}


// MARK: - Preview
#Preview { ActiveWalkView(state: ActiveWalkState()) }

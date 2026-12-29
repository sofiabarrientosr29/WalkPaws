import Combine

/// Lo que cualquier pantalla puede pedir a `BaseScreen`: enseñar una alerta o cerrarse.
@MainActor
class UIState: ObservableObject
{
    @Published var alert: AppAlert?
    @Published var isClosed = false
}

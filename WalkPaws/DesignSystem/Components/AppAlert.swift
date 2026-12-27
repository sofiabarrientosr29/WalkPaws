import SwiftUI

struct AppAlert
{
    let title: String
    let message: String
    var onAccept: (() -> Void)?
}

extension View
{
    func appAlert(_ alert: Binding<AppAlert?>) -> some View
    {
        self.alert(
            alert.wrappedValue?.title ?? "",
            isPresented: Binding(
                get: { alert.wrappedValue != nil },
                set: { if !$0 { alert.wrappedValue = nil } }
            ),
            presenting: alert.wrappedValue
        )
        {
            item in
            Button("Aceptar") { item.onAccept?() }
        }
        message:
        {
            item in
            Text(item.message)
        }
    }
}

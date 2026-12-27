import Supabase
import SwiftUI

/// Elegir cuántos puntos regalar a un perro.
struct DonatePointsView: View
{
    let dog: Dog
    let onDonate: (Int) -> Void
    
    @State private var balance: Int?
    @State private var points = 1
    @State private var hasError = false
    @State private var isSending = false
    @State private var isConfirming = false
    @State private var donated: Int?
    @State private var alert: AppAlert?
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View
    {
        ScrollView
        {
            VStack(spacing: 18)
            {
                Image("dog_\(dog.coat.rawValue)_1")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 120)
                    .accessibilityHidden(true)
                
                content
            }
            .frame(maxWidth: .infinity)
            .padding(24)
            .padding(.top, 10)
        }
        .background(Colors.beis)
        .presentationDetents([.fraction(0.7), .large])
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled(isSending)
        .appAlert($alert)
        .task { await loadBalance() }
    }
    
    @ViewBuilder
    private var content: some View
    {
        if let donated
        {
            title("¡Gracias!", "\(dog.name) ha recibido \(Self.text(donated)) de tu parte.")
            PrimaryButton(title: "Listo") { dismiss() }
        }
        else if hasError
        {
            title("No se pudo cargar", "Revisa tu conexión.")
            PrimaryButton(title: "Reintentar") { Task { await loadBalance() } }
        }
        else if let balance
        {
            if balance > 0
            {
                title("Dona a \(dog.name)", "Tienes \(Self.text(balance))")
                picker(balance)
                
                PrimaryButton(title: "Donar \(Self.text(points))", isLoading: isSending) { isConfirming = true }
                    .confirmationDialog("¿Donar \(Self.text(points)) a \(dog.name)? No se puede deshacer.", isPresented: $isConfirming, titleVisibility: .visible)
                    {
                        Button("Donar") { donate() }
                    }
            }
            else
            {
                title("Aún no tienes puntos", "Pasea a un perro para ganarlos: 10 por cada kilómetro.")
                PrimaryButton(title: "Entendido") { dismiss() }
            }
        }
        else
        {
            ProgressView().tint(Colors.darkGreen).padding(.top, 30)
        }
    }
    
    private func title(_ title: String, _ message: String) -> some View
    {
        VStack(spacing: 4)
        {
            Text(title)
                .font(Fonts.hand(28))
                .foregroundStyle(Colors.darkGreen)
                .accessibilityAddTraits(.isHeader)
            
            Text(message)
                .font(Fonts.Manrope.medium(16))
                .foregroundStyle(Colors.green)
        }
        .multilineTextAlignment(.center)
    }
    
    private func picker(_ balance: Int) -> some View
    {
        VStack(spacing: 14)
        {
            HStack(spacing: 22)
            {
                stepButton("minus", label: "Quitar un punto", isEnabled: points > 1) { points -= 1 }
                
                Text(points, format: .number)
                    .font(Fonts.hand(48))
                    .foregroundStyle(Colors.darkGreen)
                    .contentTransition(.numericText())
                    .frame(minWidth: 100)
                
                stepButton("plus", label: "Añadir un punto", isEnabled: points < balance) { points += 1 }
            }
            
            HStack(spacing: 10)
            {
                ForEach([10, 25, 50].filter { $0 < balance }, id: \.self)
                {
                    value in
                    chip(value.formatted(), isOn: points == value) { points = value }
                }
                
                chip("Todos", isOn: points == balance) { points = balance }
            }
        }
        .animation(.snappy, value: points)
        .disabled(isSending)
        .frame(maxWidth: .infinity)
        .padding(18)
        .sketchCard(fill: Colors.softYellow, seed: 37)
    }
    
    private func stepButton(_ icon: String, label: String, isEnabled: Bool, action: @escaping () -> Void) -> some View
    {
        Button(action: action)
        {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Colors.beis)
                .frame(width: 46, height: 46)
                .background(Colors.orange, in: SketchShape(radius: 23, seed: 3))
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.4)
        .accessibilityLabel(label)
    }
    
    private func chip(_ title: String, isOn: Bool, action: @escaping () -> Void) -> some View
    {
        Button(action: action)
        {
            Text(title)
                .font(Fonts.Manrope.bold(14))
                .foregroundStyle(isOn ? Colors.beis : Colors.darkGreen)
                .padding(.horizontal, 16)
                .frame(height: 38)
                .sketchCard(fill: isOn ? Colors.darkGreen : .white, lineWidth: 1.4, radius: 19, seed: UInt64(title.count), offset: isOn ? 0 : 2)
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
    }
    
    private static func text(_ points: Int) -> String
    {
        points == 1 ? "1 punto" : "\(points.formatted()) puntos"
    }
    
    // MARK: - Requests
    private func loadBalance() async
    {
        hasError = false
        
        do { balance = try await PointsRequest.shared.getBalance() }
        catch
        {
            guard !Task.isCancelled else { return }
            print("ERROR LOAD BALANCE:", error)
            hasError = true
        }
    }
    
    private func donate()
    {
        let amount = points
        isSending = true
        
        Task
        {
            defer { isSending = false }
            
            do
            {
                balance = try await PointsRequest.shared.donate(amount, to: dog.id)
                donated = amount
                onDonate(amount)
            }
            catch
            {
                print("ERROR DONATE:", error)
                let isShort = (error as? PostgrestError)?.message == "not_enough_points"
                alert = AppAlert(title: "No se pudo donar", message: isShort ? "No tienes puntos suficientes." : "Revisa tu conexión e inténtalo de nuevo.")
            }
        }
    }
}

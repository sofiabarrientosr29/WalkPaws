import Supabase
import SwiftUI

/// Elegir cuántos puntos regalar a un perro.
struct DonatePointsView: View
{
    let dog: Dog
    
    @State private var balance: Int?
    @State private var points = 1
    @State private var hasError = false
    @State private var isSending = false
    @State private var donated: Int?
    @State private var alert: AppAlert?
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View
    {
        ScrollView
        {
            VStack(spacing: 18)
            {
                DogPortrait(dog: dog, size: 120)
                
                content
            }
            .frame(maxWidth: .infinity)
            .padding(24)
            .padding(.top, 10)
        }
        .detailScreen(canSwipeBack: !isSending)
        .appAlert($alert)
        .task { await loadBalance() }
    }
    
    @ViewBuilder
    private var content: some View
    {
        if let donated
        {
            title(tr("¡Gracias!"), tr("\(dog.name) ha recibido \(Self.text(donated)) de tu parte."))
            PrimaryButton(title: tr("Listo")) { dismiss() }
        }
        else if hasError
        {
            title(tr("No se pudo cargar"), tr("Revisa tu conexión."))
            PrimaryButton(title: tr("Reintentar")) { Task { await loadBalance() } }
        }
        else if let balance
        {
            if dog.operationLeft == 0
            {
                title(tr("¡Conseguido!"), tr("La operación de \(dog.name) ya está cubierta. Gracias por querer ayudar."))
                PrimaryButton(title: tr("Entendido")) { dismiss() }
            }
            else if balance > 0
            {
                title(tr("Dona a \(dog.name)"), tr("Tienes \(Self.text(balance))"))
                picker(min(balance, dog.operationLeft ?? balance))
                
                PrimaryButton(title: tr("Donar \(Self.text(points))"), isLoading: isSending) 
                {
                    alert = .confirm(tr("¿Donar \(Self.text(points)) a \(dog.name)?"), message: tr("No se puede deshacer."), accept: tr("Donar"), action: donate)
                }
            }
            else
            {
                title(tr("Aún no tienes puntos"), tr("Pasea a un perro para ganarlos: 10 por cada kilómetro."))
                PrimaryButton(title: tr("Entendido")) { dismiss() }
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
                stepButton("minus", label: tr("Quitar un punto"), isEnabled: points > 1) { points -= 1 }
                
                Text(points, format: .number)
                    .font(Fonts.hand(48))
                    .foregroundStyle(Colors.darkGreen)
                    .contentTransition(.numericText())
                    .frame(minWidth: 100)
                
                stepButton("plus", label: tr("Añadir un punto"), isEnabled: points < balance) { points += 1 }
            }
            
            HStack(spacing: 10)
            {
                ForEach([10, 25, 50].filter { $0 < balance }, id: \.self)
                {
                    value in
                    chip(value.formatted(.number.locale(AppLanguage.shared.locale)), isOn: points == value) { points = value }
                }
                
                chip(balance == dog.operationLeft ? tr("Lo que falta") : tr("Todos"), isOn: points == balance) { points = balance }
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
        points == 1 ? tr("1 punto") : tr("\(points.formatted(.number.locale(AppLanguage.shared.locale))) puntos")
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
            }
            catch
            {
                print("ERROR DONATE:", error)
                
                let message = switch (error as? PostgrestError)?.message
                {
                case "not_enough_points": tr("No tienes puntos suficientes.")
                case "goal_reached": tr("Alguien ha donado antes y ya falta menos. Vuelve atrás para ver cuánto queda.")
                case "shelter_blocked": tr("Este refugio tiene una factura sin entregar. Sus donaciones están en pausa.")
                case "dog_unavailable": tr("Este perro ya no está en el refugio.")
                default: tr("Revisa tu conexión e inténtalo de nuevo.")
                }
                
                alert = AppAlert(title: tr("No se pudo donar"), message: message)
            }
        }
    }
}

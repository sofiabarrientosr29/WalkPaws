import MapKit
import SwiftUI

/// Paseo en curso: mapa, recorrido y contadores.
struct ActiveWalkView: View
{
    let walk: ActiveWalk
    
    @Environment(WalkSession.self) private var session
    
    @State private var camera: MapCameraPosition = .userLocation(fallback: .automatic)
    @State private var isConfirmingFinish = false
    @State private var isConfirmingCancel = false
    
    var body: some View
    {
        map
            .safeAreaInset(edge: .bottom, spacing: 0) { panel }
            .overlay(alignment: .top)
            {
                // Para que la hora y la batería se lean encima del mapa.
                Color.clear
                    .frame(height: 0)
                    .background(LinearGradient(colors: [Colors.beis, Colors.beis.opacity(0.6)], startPoint: .top, endPoint: .bottom), ignoresSafeAreaEdges: .top)
            }
            .overlay(alignment: .topTrailing)
            {
                Button { withAnimation { camera = .userLocation(fallback: .automatic) } } label:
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
                .accessibilityLabel("Centrar en mí")
            }
            .confirmationDialog("¿Terminar el paseo?", isPresented: $isConfirmingFinish, titleVisibility: .visible)
            {
                Button("Terminar") { Task { await session.finish() } }
            }
            .confirmationDialog("¿Cancelar el paseo? No ganarás puntos.", isPresented: $isConfirmingCancel, titleVisibility: .visible)
            {
                Button("Cancelar paseo", role: .destructive) { Task { await session.cancel() } }
                Button("Seguir paseando", role: .cancel) {}
            }
    }
    
    private var map: some View
    {
        Map(position: $camera)
        {
            if let coordinate = walk.shelter.coordinate
            {
                // Zona en la que se puede terminar.
                MapCircle(center: coordinate, radius: WalkRules.radius)
                    .foregroundStyle(Colors.yellow.opacity(0.25))
                    .stroke(Colors.orange, style: StrokeStyle(lineWidth: 2, dash: [6, 6]))
                
                Annotation(walk.shelter.name, coordinate: coordinate) { ShelterPin() }
            }
            
            if session.route.count > 1
            {
                MapPolyline(coordinates: session.route)
                    .stroke(Colors.orange, style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round))
            }
            
            UserAnnotation { DogMarker(dog: walk.dog) }
        }
        .mapStyle(.standard(pointsOfInterest: .excludingAll))
        .mapControlVisibility(.hidden)
    }
    
    private var panel: some View
    {
        let isNear = session.isNear(walk.shelter)
        
        return VStack(spacing: 14)
        {
            Text("De paseo con \(walk.dog.name)")
                .font(Fonts.hand(22))
                .foregroundStyle(Colors.darkGreen)
                .accessibilityAddTraits(.isHeader)
            
            HStack(spacing: 0)
            {
                counter("Tiempo") { Text(walk.started_at, style: .timer) }
                separator
                counter("Kilómetros") { Text(session.meters / 1000, format: .number.precision(.fractionLength(2))) }
                separator
                counter("Puntos") { Text(WalkRules.points(meters: session.meters), format: .number) }
            }
            .padding(.vertical, 12)
            .background(Colors.darkGreen, in: SketchShape(radius: 20, seed: 12, wobble: 1.6))
            
            if session.isDenied
            {
                LocationNotice(message: "Activa la ubicación para contar los kilómetros.")
            }
            else if !isNear
            {
                Text(session.distance(to: walk.shelter).map { "\(walk.shelter.name) está a \($0.distanceText). Vuelve para terminar." } ?? "Buscando tu ubicación…")
                    .font(Fonts.Manrope.bold(14))
                    .foregroundStyle(Colors.darkGreen)
                    .multilineTextAlignment(.center)
            }
            
            PrimaryButton(title: "Terminar paseo", isLoading: session.isBusy) { isConfirmingFinish = true }
                .disabled(!isNear)
                .opacity(isNear ? 1 : 0.45)
            
            Button("Cancelar paseo") { isConfirmingCancel = true }
                .font(Fonts.Manrope.bold(14))
                .foregroundStyle(Colors.gray)
                .underline()
                .disabled(session.isBusy)
        }
        .padding(20)
        .background
        {
            UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28)
                .fill(Colors.beis)
                .shadow(color: Colors.darkGreen.opacity(0.18), radius: 10, y: -2)
        }
    }
    
    private var separator: some View
    {
        DashedLine()
            .stroke(Colors.beis.opacity(0.6), style: StrokeStyle(lineWidth: 1.5, dash: [5, 5]))
            .frame(width: 1, height: 52)
    }
    
    private func counter(_ title: String, @ViewBuilder value: () -> some View) -> some View
    {
        VStack(spacing: 0)
        {
            value()
                .font(Fonts.hand(26))
                .monospacedDigit()
                .multilineTextAlignment(.center)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            
            Text(title).font(Fonts.Manrope.medium(12)).opacity(0.85)
        }
        .foregroundStyle(Colors.beis)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

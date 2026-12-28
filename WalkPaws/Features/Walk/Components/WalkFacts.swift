import MapKit
import SwiftUI

/// Kilómetros y tiempo de un paseo.
struct WalkFacts: View
{
    let meters: Int
    let duration: TimeInterval
    
    var body: some View
    {
        HStack(spacing: 10)
        {
            fact((Double(meters) / 1000).formatted(.number.precision(.fractionLength(2)).locale(AppLanguage.shared.locale)) + " km", icon: "point.bottomleft.forward.to.point.topright.scurvepath")
            fact(duration.durationText, icon: "clock")
        }
    }
    
    private func fact(_ text: String, icon: String) -> some View
    {
        HStack(spacing: 6)
        {
            Image(systemName: icon).foregroundStyle(Colors.orange).accessibilityHidden(true)
            Text(text).foregroundStyle(Colors.darkGreen)
        }
        .font(Fonts.Manrope.bold(14))
        .frame(maxWidth: .infinity)
        .frame(height: 34)
        .background(Colors.superLightGreen, in: .capsule)
    }
}

/// Mapa fijo con el recorrido de un paseo.
struct RouteMap: View
{
    let route: [CLLocationCoordinate2D]
    var shelter: Shelter?
    var height: CGFloat = 180
    
    var body: some View
    {
        Map(interactionModes: [])
        {
            MapPolyline(coordinates: route)
                .stroke(Colors.orange, style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
            
            if let shelter, let coordinate = shelter.coordinate
            {
                Annotation(shelter.name, coordinate: coordinate) { ShelterPin() }.annotationTitles(.hidden)
            }
        }
        .mapStyle(.standard(pointsOfInterest: .excludingAll))
        .frame(height: height)
        .clipShape(SketchShape(radius: 22, seed: 14))
        .overlay { SketchShape(radius: 22, seed: 14).stroke(Colors.darkGreen, lineWidth: 2) }
        .allowsHitTesting(false)
        .accessibilityElement()
        .accessibilityLabel("Mapa del recorrido")
    }
}

extension Array where Element == [Double]
{
    /// Recorrido tal y como se guarda en Supabase: pares de latitud y longitud.
    var coordinates: [CLLocationCoordinate2D]
    {
        filter { $0.count == 2 }.map { CLLocationCoordinate2D(latitude: $0[0], longitude: $0[1]) }
    }
}

extension Array where Element == CLLocationCoordinate2D
{
    /// Reduce el recorrido a unos pocos puntos: el dibujo es el mismo y ocupa mucho menos.
    func simplified(maxPoints: Int = 300) -> [[Double]]
    {
        guard count > 1 else { return [] }
        
        let total = Swift.min(count, maxPoints)
        
        return (0..<total).map
        {
            let point = self[$0 * (count - 1) / (total - 1)]
            return [(point.latitude * 100_000).rounded() / 100_000, (point.longitude * 100_000).rounded() / 100_000]
        }
    }
}

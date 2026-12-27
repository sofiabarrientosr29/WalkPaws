import MapKit
import SwiftUI

/// Primer paso: a qué refugio voy.
struct WalkStartView: View
{
    @Binding var isScrolled: Bool
    
    @Environment(WalkSession.self) private var session
    
    @State private var shelters: [Shelter] = []
    @State private var hasLoaded = false
    @State private var selected: Shelter?
    
    private var sorted: [Shelter]
    {
        guard session.location != nil else { return shelters }
        return shelters.sorted { (session.distance(to: $0) ?? .infinity) < (session.distance(to: $1) ?? .infinity) }
    }
    
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 16)
            {
                VStack(alignment: .leading, spacing: 2)
                {
                    Text("¿A quién paseamos hoy?")
                        .font(Fonts.hand(27))
                        .foregroundStyle(Colors.darkGreen)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .accessibilityAddTraits(.isHeader)
                    
                    Text("Acércate a un refugio y elige a tu compañero")
                        .font(Fonts.Manrope.medium(15))
                        .foregroundStyle(Colors.green)
                }
                
                if session.isDenied { LocationNotice(message: "Activa la ubicación para saber qué refugio tienes cerca.") }
                
                map
                list
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 24)
        }
        .refreshable { await load() }
        .onScrollGeometryChange(for: Bool.self, of: { $0.contentOffset.y > 0 }) { isScrolled = $1 }
        .onAppear { session.watch() }
        .onDisappear { session.unwatch() }
        .task { await load() }
        .sheet(item: $selected, onDismiss: { Task { await load() } }) { ShelterDetailView(shelter: $0) }
    }
    
    private var map: some View
    {
        Map
        {
            ForEach(shelters)
            {
                shelter in
                if let coordinate = shelter.coordinate
                {
                    Annotation(shelter.name, coordinate: coordinate)
                    {
                        Button { selected = shelter } label: { ShelterPin() }
                            .buttonStyle(.plain)
                            .accessibilityLabel(shelter.name)
                    }
                }
            }
            
            UserAnnotation()
        }
        .mapStyle(.standard(pointsOfInterest: .excludingAll))
        .frame(height: 230)
        .clipShape(SketchShape(radius: 22, seed: 14))
        .overlay { SketchShape(radius: 22, seed: 14).stroke(Colors.darkGreen, lineWidth: 2) }
    }
    
    @ViewBuilder
    private var list: some View
    {
        if shelters.isEmpty
        {
            Group
            {
                if hasLoaded
                {
                    Text("No se pudieron cargar los refugios. Desliza hacia abajo para reintentar.")
                        .font(Fonts.Manrope.medium(15))
                        .foregroundStyle(Colors.gray)
                        .multilineTextAlignment(.center)
                }
                else { ProgressView().tint(Colors.darkGreen) }
            }
            .frame(maxWidth: .infinity, minHeight: 100)
        }
        else
        {
            ForEach(sorted)
            {
                shelter in
                Button { selected = shelter } label: { row(shelter) }
                    .buttonStyle(.plain)
            }
        }
    }
    
    private func row(_ shelter: Shelter) -> some View
    {
        let isNear = session.isNear(shelter)
        let dogs = shelter.dogs_count ?? 0
        
        return HStack(spacing: 12)
        {
            ShelterPhoto(url: shelter.profile_image_url)
                .frame(width: 58, height: 58)
                .clipShape(SketchShape(radius: 14, seed: 8))
            
            VStack(alignment: .leading, spacing: 3)
            {
                Text(shelter.name).font(Fonts.hand(17)).foregroundStyle(Colors.darkGreen)
                
                Text("\(shelter.city) · \(dogs == 1 ? "1 perro" : "\(dogs) perros")")
                    .font(Fonts.Manrope.medium(13))
                    .foregroundStyle(Colors.gray)
            }
            .lineLimit(1)
            
            Spacer(minLength: 0)
            
            if let distance = session.distance(to: shelter)
            {
                Text(isNear ? "¡Estás aquí!" : distance.distanceText)
                    .font(Fonts.Manrope.bold(13))
                    .foregroundStyle(Colors.darkGreen)
                    .padding(.horizontal, 10)
                    .frame(height: 28)
                    .background(isNear ? Colors.yellow : Colors.superLightGreen, in: .capsule)
                    .fixedSize()
            }
        }
        .padding(12)
        .sketchCard(fill: isNear ? Colors.softYellow : .white, seed: UInt64(shelter.name.count + 10))
        .contentShape(.rect)
    }
    
    private func load() async
    {
        if let result = try? await ShelterRequest.shared.getShelters() { shelters = result }
        if !Task.isCancelled { hasLoaded = true }
    }
}

import MapKit
import SwiftUI

/// Buscador de refugios con filtros y mapa. Lo comparten Pasear y las visitas.
struct ShelterFinder<Header: View>: View
{
    @Binding var isScrolled: Bool
    let onSelect: (Shelter) -> Void
    @ViewBuilder let header: Header
    
    @Environment(WalkSession.self) private var session
    
    @State private var shelters: [Shelter] = []
    @State private var hasLoaded = false
    @State private var text = ""
    @State private var filters = ShelterFilters()
    @State private var limit = 6
    @State private var camera: MapCameraPosition = .automatic
    
    private let pageSize = 6
    
    private var isSearching: Bool { !text.trimmed.isEmpty || !filters.isEmpty }
    
    private var cities: [String] { Set(shelters.map(\.city)).sorted() }
    
    /// Sin ubicación no se puede filtrar por distancia, así que no se ofrece.
    private var options: [ShelterFilter] { (session.location == nil ? [] : [.close]) + [.withDogs, .following, .topRated] }
    
    /// Los que coinciden con la búsqueda y los filtros, primero los más cercanos.
    private var matches: [Shelter]
    {
        let text = text.trimmed
        var result = shelters
        
        if session.location != nil { result.sort { (session.distance(to: $0) ?? .infinity) < (session.distance(to: $1) ?? .infinity) } }
        if !text.isEmpty { result = result.filter { [$0.name, $0.city, $0.address].contains { $0.localizedStandardContains(text) } } }
        
        return filters.apply(to: result, distance: session.distance)
    }
    
    var body: some View
    {
        ScrollView
        {
            let matches = matches
            
            VStack(alignment: .leading, spacing: 16)
            {
                header
                
                if session.isDenied { LocationNotice(message: tr("Activa la ubicación para saber qué refugio tienes cerca.")) }
                
                SearchField(placeholder: tr("Nombre, ciudad o calle"), text: $text)
                
                ShelterFilterBar(filters: $filters, cities: cities, options: options)
                    .padding(.horizontal, -20)
                
                // Al escribir, el teclado taparía los resultados si el mapa siguiera encima.
                if text.trimmed.isEmpty, shelters.isEmpty || !matches.isEmpty { map(matches) }
                
                results(matches)
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.immediately)
        .refreshable { await load() }
        .onChange(of: text) { limit = pageSize }
        .onChange(of: filters)
        {
            limit = pageSize
            withAnimation { camera = .automatic }
        }
        .onScrollGeometryChange(for: Bool.self, of: { $0.contentOffset.y > 0 }) { isScrolled = $1 }
        .onAppear { session.watch() }
        .onDisappear { session.unwatch() }
        .task { await load() }
    }
    
    private func map(_ shelters: [Shelter]) -> some View
    {
        // El límite evita que, con un solo refugio, el mapa se acerque tanto que no se reconozca nada.
        Map(position: $camera, bounds: MapCameraBounds(minimumDistance: 6_000))
        {
            ForEach(shelters)
            {
                shelter in
                if let coordinate = shelter.coordinate
                {
                    Annotation(shelter.name, coordinate: coordinate)
                    {
                        Button { onSelect(shelter) } label: { ShelterPin() }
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
    private func results(_ matches: [Shelter]) -> some View
    {
        if shelters.isEmpty
        {
            Group
            {
                if hasLoaded { hint(tr("No se pudieron cargar los refugios. Desliza hacia abajo para reintentar.")) }
                else { ProgressView().tint(Colors.darkGreen) }
            }
            .frame(maxWidth: .infinity, minHeight: 100)
        }
        else if matches.isEmpty
        {
            VStack(spacing: 14)
            {
                DoodleMessage(image: .dogSearch, title: tr("Aquí no huele a nada"), message: tr("Prueba con otra búsqueda."))
                
                if !filters.isEmpty { textButton(tr("Quitar filtros")) { filters = ShelterFilters() } }
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 12)
        }
        else if isSearching
        {
            title(matches.count == 1 ? tr("1 refugio") : tr("\(matches.count) refugios"))
            rows(matches.prefix(limit))
            
            if matches.count > limit
            {
                textButton(tr("Ver más")) { limit += pageSize }.frame(maxWidth: .infinity)
            }
        }
        // Sin buscar nada no se enseñan todos: podrían ser muchísimos.
        else if session.location != nil
        {
            title(tr("Los más cercanos"))
            rows(matches.prefix(3))
        }
        else
        {
            hint(tr("Busca un refugio o tócalo en el mapa.")).frame(maxWidth: .infinity)
        }
    }
    
    private func rows(_ shelters: ArraySlice<Shelter>) -> some View
    {
        ForEach(shelters)
        {
            shelter in
            Button { onSelect(shelter) } label: { row(shelter) }
                .buttonStyle(.plain)
        }
    }
    
    private func title(_ text: String) -> some View
    {
        Text(text).font(Fonts.hand(18)).foregroundStyle(Colors.darkGreen).accessibilityAddTraits(.isHeader)
    }
    
    private func hint(_ text: String) -> some View
    {
        Text(text)
            .font(Fonts.Manrope.medium(15))
            .foregroundStyle(Colors.gray)
            .multilineTextAlignment(.center)
    }
    
    private func textButton(_ title: String, action: @escaping () -> Void) -> some View
    {
        Button(title, action: action)
            .font(Fonts.Manrope.bold(15))
            .foregroundStyle(Colors.darkGreen)
            .underline()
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
                
                Text("\(shelter.city) · \(dogs == 1 ? tr("1 perro") : tr("\(dogs) perros"))")
                    .font(Fonts.Manrope.medium(13))
                    .foregroundStyle(Colors.gray)
            }
            .lineLimit(1)
            
            Spacer(minLength: 0)
            
            if let distance = session.distance(to: shelter)
            {
                Text(isNear ? tr("¡Estás aquí!") : distance.distanceText)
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

import SwiftUI

struct SearchView: View
{
    @Bindable var viewModel: SearchViewModel
    @Binding var isScrolled: Bool
    
    @Environment(Router.self) private var router
    
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 16)
            {
                SearchField(placeholder: viewModel.placeholder, text: $viewModel.query.text)
                    .padding(.horizontal, 20)
                
                SearchTypePicker(selection: $viewModel.query.type)
                    .padding(.horizontal, 20)
                
                if viewModel.query.type == .shelters
                {
                    ShelterFilterBar(filters: $viewModel.filters, cities: viewModel.cities) { if $0 == .nearby { viewModel.location.request() } }
                    
                    if viewModel.filters.options.contains(.nearby), viewModel.location.isDenied
                    {
                        LocationNotice(message: tr("Activa la ubicación para ordenar por cercanía.")).padding(.horizontal, 20)
                    }
                }
                
                if viewModel.query.type == .dogs { DogFilterBar(filters: $viewModel.dogFilters, cities: viewModel.dogCities) }
                
                results.padding(.horizontal, 20)
            }
            .padding(.top, 6)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.immediately)
        .refreshable { await viewModel.search() }
        .onScrollGeometryChange(for: Bool.self, of: { $0.contentOffset.y > 0 }) { isScrolled = $1 }
        .task(id: viewModel.query) { await viewModel.search() }
        .task { await viewModel.loadFollowing() }
    }
    
    @ViewBuilder
    private var results: some View
    {
        if viewModel.isEmpty
        {
            emptyState
                .frame(maxWidth: .infinity)
                .padding(.top, 24)
        }
        else if viewModel.query.type == .shelters
        {
            let shelters = viewModel.visibleShelters
            
            LazyVStack(alignment: .leading, spacing: 16)
            {
                Text(shelters.count == 1 ? "1 refugio" : "\(shelters.count) refugios")
                    .font(Fonts.hand(18))
                    .foregroundStyle(Colors.darkGreen)
                
                ForEach(shelters)
                {
                    shelter in
                    ShelterCard(
                        shelter: shelter,
                        distance: viewModel.location.distance(to: shelter),
                        isLoading: viewModel.loadingFollowIds.contains(shelter.id)
                    )
                    {
                        Task { await viewModel.toggleFollow(shelter) }
                    }
                    .onTapGesture { router.open(shelter) }
                    .accessibilityAction(named: "Ver refugio") { router.open(shelter) }
                }
            }
        }
        else if viewModel.query.type == .dogs
        {
            let dogs = viewModel.visibleDogs
            
            Text(dogs.count == 1 ? "1 perro" : "\(dogs.count) perros")
                .font(Fonts.hand(18))
                .foregroundStyle(Colors.darkGreen)
            
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible())], spacing: 16)
            {
                ForEach(dogs)
                {
                    dog in
                    Button { if let shelter = dog.shelter { router.open(dog, shelter) } } label: { DogCard(dog: dog) }
                        .buttonStyle(.plain)
                }
            }
        }
        else
        {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible())], spacing: 16)
            {
                ForEach(viewModel.profiles)
                {
                    profile in
                    UserCard(
                        profile: profile,
                        avatarURL: profile.avatar_path.flatMap { viewModel.avatarURLs[$0] },
                        isFollowing: viewModel.followingIds.contains(profile.id),
                        isLoading: viewModel.loadingFollowIds.contains(profile.id),
                        isMe: profile.id == viewModel.currentUserId
                    )
                    {
                        Task { await viewModel.toggleFollow(profile) }
                    }
                    .onTapGesture { router.open(profile) }
                    .accessibilityAction(named: "Ver perfil") { router.open(profile) }
                }
            }
        }
    }
    
    @ViewBuilder
    private var emptyState: some View
    {
        if viewModel.isLoading
        {
            ProgressView().tint(Colors.darkGreen).padding(.top, 40)
        }
        else if viewModel.hasError
        {
            VStack(spacing: 14)
            {
                DoodleMessage(image: .dogSearch, title: tr("Hemos perdido el rastro"), message: tr("No se pudieron cargar los datos."))
                textButton(tr("Reintentar")) { Task { await viewModel.search() } }
            }
        }
        else
        {
            VStack(spacing: 14)
            {
                DoodleMessage(image: .dogSearch, title: tr("Aquí no huele a nada"), message: tr("Prueba con otra búsqueda."))
                
                if viewModel.hasFilters
                {
                    textButton(tr("Quitar filtros")) { viewModel.clearFilters() }
                }
            }
        }
    }
    
    private func textButton(_ title: String, action: @escaping () -> Void) -> some View
    {
        Button(title, action: action)
            .font(Fonts.Manrope.bold(15))
            .foregroundStyle(Colors.darkGreen)
            .underline()
    }
}

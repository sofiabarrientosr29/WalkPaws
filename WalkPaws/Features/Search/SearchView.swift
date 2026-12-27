import SwiftUI

struct SearchView: View
{
    @Bindable var viewModel: SearchViewModel
    @Binding var isScrolled: Bool
    
    @State private var selected: Shelter?
    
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
                    ShelterFilterBar(viewModel: viewModel)
                    
                    if viewModel.filters.contains(.nearby), viewModel.location.isDenied
                    {
                        LocationNotice(message: "Activa la ubicación para ordenar por cercanía.").padding(.horizontal, 20)
                    }
                }
                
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
        .sheet(item: $selected, onDismiss: { Task { await viewModel.search() } }) { ShelterDetailView(shelter: $0) }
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
                    .onTapGesture { selected = shelter }
                    .accessibilityAction(named: "Ver refugio") { selected = shelter }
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
                        isFollowing: viewModel.followingIds.contains(profile.id),
                        isLoading: viewModel.loadingFollowIds.contains(profile.id),
                        isMe: profile.id == viewModel.currentUserId
                    )
                    {
                        Task { await viewModel.toggleFollow(profile) }
                    }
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
                DoodleMessage(image: "art_dog_search", title: "Hemos perdido el rastro", message: "No se pudieron cargar los datos.")
                textButton("Reintentar") { Task { await viewModel.search() } }
            }
        }
        else
        {
            VStack(spacing: 14)
            {
                DoodleMessage(image: "art_dog_search", title: "Aquí no huele a nada", message: "Prueba con otra búsqueda.")
                
                if viewModel.query.type == .shelters, viewModel.hasFilters
                {
                    textButton("Quitar filtros") { viewModel.clearFilters() }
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

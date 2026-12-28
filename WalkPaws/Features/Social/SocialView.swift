import SwiftUI

struct SocialView: View
{
    @Bindable var viewModel: SocialViewModel
    @Binding var isScrolled: Bool
    
    @Environment(Router.self) private var router
    
    var body: some View
    {
        ScrollView
        {
            LazyVStack(spacing: 18)
            {
                createButton
                filters
                content
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 28)
        }
        .refreshable { await viewModel.load() }
        .onScrollGeometryChange(for: Bool.self, of: { $0.contentOffset.y > 0 }) { isScrolled = $1 }
        .task(id: viewModel.filter) { await viewModel.load() }
    }
    
    private var createButton: some View
    {
        Button { router.open { CreatePostView() } } label:
        {
            HStack(spacing: 14)
            {
                VStack(alignment: .leading, spacing: 2)
                {
                    Text("¡Cuéntanos tu paseo!").font(Fonts.hand(22)).foregroundStyle(Colors.darkGreen)
                    Text("Comparte fotos, vídeos y tu recorrido").font(Fonts.Manrope.medium(14)).foregroundStyle(Colors.green)
                }
                
                Spacer(minLength: 0)
                
                Image(systemName: "plus")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Colors.beis)
                    .frame(width: 48, height: 48)
                    .background(Colors.orange, in: SketchShape(radius: 24, seed: 3))
            }
            .padding(16)
            .sketchCard(fill: Colors.softOrange, seed: 33)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Crear publicación")
    }
    
    private var filters: some View
    {
        ScrollView(.horizontal, showsIndicators: false)
        {
            HStack(spacing: 10)
            {
                ForEach(PostFilter.allCases, id: \.self)
                {
                    filter in
                    let isOn = viewModel.filter == filter
                    
                    Button { viewModel.filter = filter } label: { SketchChip(title: filter.title, isOn: isOn) }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
            .padding(.vertical, 2)
        }
        .scrollClipDisabled()
    }
    
    @ViewBuilder
    private var content: some View
    {
        if viewModel.isLoading
        {
            ProgressView().tint(Colors.darkGreen).padding(.top, 60)
        }
        else if viewModel.hasError, viewModel.posts.isEmpty
        {
            DoodleMessage(image: .dogSearch, title: tr("Hemos perdido el rastro"), message: tr("No se pudieron cargar las publicaciones. Desliza hacia abajo para reintentar."))
                .padding(.top, 30)
        }
        else if viewModel.posts.isEmpty
        {
            DoodleMessage(image: .dogSit, title: tr("Aún no hay publicaciones"), message: emptyMessage)
                .padding(.top, 30)
        }
        
        PostList(viewModel: viewModel)
    }
    
    private var emptyMessage: String
    {
        switch viewModel.filter
        {
        case .all: tr("Sé la primera persona en compartir su paseo.")
        case .following: tr("Aquí verás lo que publiquen las personas que sigues.")
        case .mine: tr("Comparte tu primer paseo con los demás.")
        }
    }
}

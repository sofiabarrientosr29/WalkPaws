import SwiftUI

struct ShelterDetailView: View
{
    @State private var shelter: Shelter
    @State private var dogs: [Dog] = []
    @State private var isLoadingDogs = true
    @State private var hasDogsError = false
    @State private var isUpdatingFollow = false
    @State private var alert: AppAlert?
    
    @Environment(Router.self) private var router
    @Environment(AppSession.self) private var session
    
    init(shelter: Shelter)
    {
        _shelter = State(initialValue: shelter)
    }
    
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 20)
            {
                ShelterPhoto(url: shelter.banner_image_url ?? shelter.profile_image_url)
                    .frame(height: 210)
                    .clipShape(SketchShape(radius: 22, seed: 14))
                    .overlay { SketchShape(radius: 22, seed: 14).stroke(Colors.darkGreen, lineWidth: 2) }
                
                header
                actions
                if !session.isShelter { PrimaryButton(title: tr("Proponer una visita")) { router.open { VisitEditorView(shelter: shelter) } } }
                
                DetailSection(title: tr("Sus perros")) { dogsGrid }
                
                if let description = shelter.description, !description.isEmpty
                {
                    DetailSection(title: tr("Sobre el refugio"))
                    {
                        Text(description)
                            .font(Fonts.Manrope.medium(15))
                            .foregroundStyle(Colors.green)
                    }
                }
                
                ReviewsSection(subject: .shelter(shelter.id), name: shelter.name)
                {
                    shelter.reviews_count = $0.count
                    shelter.average_rating = $0.isEmpty ? nil : Double($0.map(\.rating).reduce(0, +)) / Double($0.count)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .detailScreen()
        .appAlert($alert)
        .task { await loadDogs() }
    }
    
    // MARK: - Sections
    private var header: some View
    {
        HStack(alignment: .top)
        {
            VStack(alignment: .leading, spacing: 6)
            {
                Text(shelter.name)
                    .font(Fonts.hand(28))
                    .foregroundStyle(Colors.darkGreen)
                    .accessibilityAddTraits(.isHeader)
                
                Text("\(shelter.address), \(shelter.city)")
                    .font(Fonts.Manrope.medium(14))
                    .foregroundStyle(Colors.gray)
                
                RatingLabel(shelter: shelter)
            }
            
            Spacer(minLength: 8)
            
            if !session.isShelter
            {
                FollowButton(isFollowing: shelter.is_following ?? false, isLoading: isUpdatingFollow, action: toggleFollow)
                    .padding(.top, 6)
            }
        }
    }
    
    private var actions: some View
    {
        HStack(spacing: 14)
        {
            if let url = shelter.directionsURL { link(tr("Cómo llegar"), icon: "map", url: url, fill: Colors.leaf) }
            if let url = phoneURL { link(tr("Llamar"), icon: "phone", url: url, fill: Colors.softOrange) }
        }
    }
    
    private func link(_ title: String, icon: String, url: URL, fill: Color) -> some View
    {
        Link(destination: url)
        {
            Label(title, systemImage: icon)
                .font(Fonts.Manrope.bold(15))
                .foregroundStyle(Colors.darkGreen)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .sketchCard(fill: fill, seed: UInt64(title.count))
        }
    }
    
    @ViewBuilder
    private var dogsGrid: some View
    {
        if isLoadingDogs
        {
            ProgressView().tint(Colors.darkGreen).frame(maxWidth: .infinity)
        }
        else if dogs.isEmpty
        {
            Text(hasDogsError ? "No se pudieron cargar los perros." : "Todavía no ha añadido perros.")
                .font(Fonts.Manrope.medium(15))
                .foregroundStyle(Colors.gray)
        }
        else
        {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible())], spacing: 14)
            {
                ForEach(dogs)
                {
                    dog in
                    Button { router.open(dog, shelter) } label: { DogCard(dog: dog) }
                        .buttonStyle(.plain)
                }
            }
        }
    }
    
    // MARK: - Links
    private var phoneURL: URL?
    {
        guard let phone = shelter.phone?.filter({ $0.isNumber || $0 == "+" }), !phone.isEmpty else { return nil }
        return URL(string: "tel:\(phone)")
    }
    
    // MARK: - Requests
    private func loadDogs() async
    {
        do
        {
            dogs = try await DogRequest.shared.getDogs(shelterId: shelter.id)
            hasDogsError = false
        }
        catch
        {
            guard !Task.isCancelled else { return }
            print("ERROR LOAD DOGS:", error)
            hasDogsError = true
        }
        
        isLoadingDogs = false
    }
    
    private func toggleFollow()
    {
        let shouldFollow = !(shelter.is_following ?? false)
        isUpdatingFollow = true
        
        Task
        {
            defer { isUpdatingFollow = false }
            
            do
            {
                if shouldFollow { try await ShelterRequest.shared.followShelter(shelter.id) }
                else { try await ShelterRequest.shared.unfollowShelter(shelter.id) }
                
                shelter.is_following = shouldFollow
            }
            catch
            {
                alert = AppAlert(title: tr("Error"), message: tr("No se pudo actualizar. Inténtalo de nuevo."))
            }
        }
    }
}

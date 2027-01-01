import Foundation

/// Datos inventados para las previews. La app no los usa.
@MainActor
enum PreviewData
{
  static let noAction: () -> Void = {}
  static let photoURL = photo("1509463545580-61e747a6a12f")
  static let photoURLs = [photoURL, photo("1509046856099-5ca77b63600e"), photo("1552408862-94b948ad4fb4")]
  static let avatarURL = photo("1657110605851-ebd3a5fcf650")
  static let route = [[37.9838, -1.1299], [37.9851, -1.1312], [37.9868, -1.1301], [37.9872, -1.1276], [37.9857, -1.1262], [37.9841, -1.1278]]
  
  
  // MARK: - Modelos
  static let shelter = Shelter(
    name: "Patitas Felices", description: "Un refugio pequeño con mucho campo para correr.", address: "Calle Mayor, 1", city: "Murcia",
    latitude: 37.9838, longitude: -1.1299, phone: "+34600000000", dogsCount: 3, createdAt: daysAgo(400), averageRating: 4.7, reviewsCount: 13, isFollowing: true
  )
  static let otherShelter = Shelter(name: "Huellas del Sur", address: "Avenida del Puerto, 8", city: "Málaga", latitude: 36.7213, longitude: -4.4214, dogsCount: 1, averageRating: 4.2, reviewsCount: 5, isFollowing: false)
  
  static let dog = Dog(
    shelterId: shelter.id, name: "Luna", breed: "Mestiza", sex: .female, birthDate: "2024-03-12", personality: ["Tranquila", "Curiosa", "Mimosa"],
    description: "Le encanta tumbarse al sol después del paseo.", walkTips: "Se para a olerlo todo. Ve sin prisa.", photoUrls: photoURLs.map(\.absoluteString),
    walksCount: 17, pointsReceived: 240, lastWalkAt: daysAgo(3), rating: 4.8, shelter: shelter
  )
  static let operationDog = Dog(
    shelterId: shelter.id, name: "Boss", breed: "Bulldog francés", birthDate: "2022-06-01", size: .small, energy: .low, coat: .black, status: .recovering,
    statusNote: "Vuelve a pasear en dos semanas.", walksCount: 12, pointsReceived: 320, lastWalkAt: daysAgo(20), operationTitle: "Operación de rodilla", operationCost: 500, operationRaised: 320, shelter: shelter
  )
  static let fundedDog = Dog(shelterId: shelter.id, name: "Kiko", breed: "Podenco", energy: .high, coat: .brown, walksCount: 4, operationTitle: "Operación de cadera", operationCost: 400, operationRaised: 400, shelter: shelter)
  static let dogs = [dog, operationDog, fundedDog]
  
  static let person = PublicProfile(firstName: "Lucía", lastName: "Martínez", walksPublic: true, bio: "Paseo los domingos por la mañana.", city: "Murcia")
  static let otherPerson = PublicProfile(firstName: "Óscar", lastName: "Valero", city: "Cartagena")
  static let profile = Profile(firstName: "Lucía", lastName: "Martínez", email: "lucia@ejemplo.com", role: "user", createdAt: daysAgo(200), walksPublic: true, bio: "Paseo los domingos por la mañana.", city: "Murcia")
  static let account = Account(id: person.id, author: .user(person), avatarURL: avatarURL)
  
  static let walks = [2, 9, 16].map { Walk(startedAt: daysAgo($0), endedAt: daysAgo($0).addingTimeInterval(2760), distance: 3060, points: 30, dog: dog, shelter: shelter) }
  static let shelterWalks = [1, 3, 5, 12, 20, 40, 75].map
  {
    ShelterWalk(userId: $0 > 10 ? person.id : otherPerson.id, dogId: dog.id, status: .completed, startedAt: daysAgo($0), endedAt: daysAgo($0).addingTimeInterval(2400), distance: 2400)
  }
  static let activeWalk = ActiveWalk(startedAt: .now.addingTimeInterval(-900), dog: dog, shelter: shelter)
  static let summary = WalkManager.Summary(walk: walks[0], dog: dog, shelter: shelter, route: route.coordinates)
  
  static let visits = [
    Visit(userId: person.id, startsAt: today(at: 23), endsAt: today(at: 23).addingTimeInterval(1800), note: "Es mi primera vez.", shelter: shelter, dog: dog),
    Visit(userId: otherPerson.id, startsAt: daysAgo(-1), endsAt: daysAgo(-1).addingTimeInterval(3600), shelter: shelter, dog: dog),
    Visit(userId: person.id, status: .accepted, startsAt: daysAgo(-2), endsAt: daysAgo(-2).addingTimeInterval(3600), shelter: shelter)
  ]
  
  static let post = Post(
    userId: person.id, title: "Conociendo Murcia con Luna", description: "Llevo dos meses en la ciudad y ella ya me la ha enseñado entera.", photoPaths: ["1", "2", "3"],
    distance: 3060, duration: 2760, route: route, createdAt: daysAgo(1), dog: dog, shelter: shelter, likesCount: 8, commentsCount: 2
  )
  static let shelterPost = Post(userId: shelter.profileId, title: "Buscamos manos para enero", description: "Nuestros perros necesitan paseos entre semana.", photoPaths: ["2"], createdAt: daysAgo(3), likesCount: 22)
  static let comments = [PostComment(userId: otherPerson.id, body: "¡Qué guapa!", createdAt: daysAgo(1)), PostComment(userId: shelter.profileId, body: "Gracias por sacarla.")]
  
  static let messages = [
    ChatMessage(senderId: person.id, body: "Hola, ¿puedo ir el sábado?", createdAt: daysAgo(1), readAt: daysAgo(1)),
    ChatMessage(senderId: shelter.profileId, body: "¡Claro! Te esperamos a las diez.")
  ]
  static let reviews = [
    Review(userId: person.id, rating: 5, comment: "Muy amables y los perros están muy bien cuidados.", createdAt: daysAgo(6)),
    Review(userId: otherPerson.id, rating: 4, createdAt: daysAgo(30))
  ]
  static let donations = [PointDonation(points: 5, createdAt: daysAgo(2), dog: operationDog), PointDonation(points: 10, createdAt: daysAgo(15), dog: fundedDog)]
  static let payout = OperationPayout(dogId: dog.id, title: "Vacunas", amount: 180, collectedAt: daysAgo(5), invoiceDueAt: daysAgo(-25))
  static let notice = AppNotice(id: "1", icon: .icnHeart, fill: Colors.softOrange, title: .messages, detail: "Óscar Valero · Conociendo Murcia con Luna", date: daysAgo(1), target: .post(post))
  
  
  // MARK: - Estados
  static var dogDetail: DogDetailState
  {
    let state = DogDetailState()
    state.dog = dog
    state.shelter = shelter
    state.rating = 4.8
    return state
  }
  
  /// Un perro con una operación por pagar.
  static var operationDetail: DogDetailState
  {
    let state = dogDetail
    state.dog = operationDog
    return state
  }
  
  static var donatePoints: DonatePointsState
  {
    let state = DonatePointsState()
    state.dog = operationDog
    state.balance = 40
    state.points = 5
    return state
  }
  
  static var home: HomeState
  {
    fillManagers()
    let state = HomeState()
    state.firstName = person.firstName
    state.dogs = dogs
    state.operationDogs = [operationDog]
    state.walks = walks
    state.points = 75
    state.hasLoaded = true
    return state
  }
  
  static var chat: ChatState
  {
    let state = ChatState()
    state.account = account
    state.messages = messages
    return state
  }
  
  static var ownProfile: ProfileState
  {
    let state = ProfileState()
    state.profile = profile
    state.walks = walks
    state.donations = donations
    state.favorites = [dog]
    state.counts = FollowTotals(followers: 12, following: 7, posts: 3)
    state.hasLoaded = true
    return state
  }
  
  static var userProfile: UserProfileState
  {
    let state = UserProfileState()
    state.profile = person
    state.avatarURL = avatarURL
    state.walks = walks
    state.isFollowing = false
    state.counts = FollowTotals(followers: 12, following: 7, posts: 3)
    state.isLoading = false
    return state
  }
  
  static var reviewList: ReviewsState
  {
    let state = ReviewsState()
    state.reviews = reviews
    state.authors = people
    state.isLoading = false
    return state
  }
  
  static var search: SearchState
  {
    let state = SearchState()
    state.shelters = [shelter, otherShelter]
    state.dogs = dogs
    state.profiles = [person, otherPerson]
    return state
  }
  
  static var shelterDetail: ShelterDetailState
  {
    let state = ShelterDetailState()
    state.shelter = shelter
    state.dogs = dogs
    state.followers = 21
    state.isLoadingDogs = false
    return state
  }
  
  static var shelterDogs: ShelterDogsState
  {
    let state = ShelterDogsState()
    state.shelter = shelter
    state.dogs = dogs
    return state
  }
  
  static var shelterFinder: ShelterFinderState
  {
    let state = ShelterFinderState()
    state.shelters = [shelter, otherShelter]
    state.filters.options = [.withDogs]
    state.hasLoaded = true
    return state
  }
  
  static var managedDog: ManagedDogState
  {
    fillManagers()
    let state = ManagedDogState()
    state.dogId = dog.id
    return state
  }
  
  static var dogEditor: DogEditorState
  {
    let state = DogEditorState()
    state.dog = operationDog
    state.draft = DogDraft(operationDog)
    return state
  }
  
  static var shelterDonations: ShelterDonationsState
  {
    fillManagers()
    return ShelterDonationsState()
  }
  
  static var agenda: ShelterAgendaState
  {
    fillManagers()
    let state = ShelterAgendaState()
    state.showsWeek = true
    return state
  }
  
  static var shelterWalkList: ShelterWalksState
  {
    fillManagers()
    return ShelterWalksState()
  }
  
  static var createPost: CreatePostState
  {
    let state = CreatePostState()
    state.walk = walks[0]
    state.route = route
    return state
  }
  
  static var social: SocialState
  {
    let state = SocialState()
    state.posts = [post, shelterPost]
    state.authors = [person.id: .user(person), otherPerson.id: .user(otherPerson), shelter.profileId: .shelter(shelter)]
    state.photoURLs = ["1": photoURLs[0], "2": photoURLs[1], "3": photoURLs[2]]
    state.isLoading = false
    return state
  }
  
  static var socialViewModel: SocialViewModel
  {
    let viewModel = SocialViewModel()
    viewModel.state = social
    return viewModel
  }
  
  static var walking: ActiveWalkState
  {
    let state = ActiveWalkState()
    state.walk = activeWalk
    return state
  }
  
  
  // MARK: - Managers
  /// Las pantallas del refugio y el calendario leen de los managers, así que también se rellenan.
  static func fillManagers()
  {
    ShelterManager.shared.preview(shelter: shelter, dogs: dogs, walks: shelterWalks, people: people, payouts: [payout])
    VisitManager.shared.preview(visits: visits, visitors: people)
  }
  
  
  // MARK: - Others
  static let people = [person.id: person, otherPerson.id: otherPerson]
  
  static func daysAgo(_ days: Int) -> Date
  {
    Calendar.current.date(byAdding: .day, value: -days, to: today(at: 11)) ?? .now
  }
  
  private static func today(at hour: Int) -> Date
  {
    Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: .now) ?? .now
  }
  
  private static func photo(_ id: String) -> URL
  {
    URL(string: "https://images.unsplash.com/photo-\(id)?w=1080&q=75&fm=jpg&fit=max") ?? URL(filePath: "/")
  }
}

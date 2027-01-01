import SwiftUI

/// Filtros de perros. Los comparten el buscador y la lista de cada refugio.
struct DogFilters: Equatable
{
  var size: DogSize?
  var energy: DogEnergy?
  var city: String?
  var breed: String?
  var age: DogAge?
  var reviews: DogReviewFilter?
  var onlyAvailable = false
  var onlyOperation = false
  
  var isEmpty: Bool { self == DogFilters() }
  
  /// Los que cumplen los filtros y el texto. Con "mejor valorados", ordenados por su nota.
  func apply(to dogs: [Dog], text: String) -> [Dog]
  {
    let text = text.trimmed
    let result = dogs.filter { dog in matches(dog) && (text.isEmpty || [dog.name, dog.breed, dog.shelter?.name ?? ""].contains { $0.localizedStandardContains(text) }) }
    return reviews == .topRated ? result.sorted { ($0.rating ?? 0) > ($1.rating ?? 0) } : result
  }
  
  private func matches(_ dog: Dog) -> Bool
  {
    (size == nil || dog.size == size)
      && (energy == nil || dog.energy == energy)
      && (city == nil || dog.shelter?.city == city)
      && (breed == nil || dog.breed == breed)
      && (age == nil || dog.years.map { DogAge.from(years: $0) } == age)
      && (reviews == nil || (dog.rating == nil) == (reviews == .withoutReviews))
      && (!onlyAvailable || dog.canWalk)
      && (!onlyOperation || (dog.operationLeft ?? 0) > 0)
  }
}

struct DogFilterBar: View
{
  @Binding var filters: DogFilters
  let dogs: [Dog]
  
  private var cities: [String] { Set(dogs.compactMap { $0.shelter?.city }).sorted() }
  private var breeds: [String] { Set(dogs.map(\.breed)).filter { !$0.isEmpty }.sorted() }
  
  var body: some View
  {
    ScrollView(.horizontal, showsIndicators: false)
    {
      HStack(spacing: 10)
      {
        if !filters.isEmpty
        {
          Button { filters = DogFilters() } label:
          {
            Image(.icnClose)
              .iconSize(17)
              .foregroundStyle(Colors.darkGreen)
              .frame(width: 36, height: 36)
              .background(Colors.yellow, in: .circle)
          }
          .buttonStyle(.plain)
          .accessibilityLabel(.clearFilters)
        }
        
        toggle(.availablePlural, icon: .icnPaw, isOn: $filters.onlyAvailable)
        toggle(.needHelp, icon: .icnHealth, isOn: $filters.onlyOperation)
        menu(.reviews, all: .allFeminine, options: DogReviewFilter.allCases, title: \.title, selection: $filters.reviews)
        menu(.breed, all: .allBreeds, options: breeds, title: { .text($0) }, selection: $filters.breed)
        menu(.age, all: .allAges, options: DogAge.allCases, title: \.title, selection: $filters.age)
        menu(.size, all: .all, options: DogSize.allCases, title: \.title, selection: $filters.size)
        menu(.energy, all: .allFeminine, options: DogEnergy.allCases, title: \.title, selection: $filters.energy)
        if !cities.isEmpty { menu(.city, all: .allCities, options: cities, title: { .text($0) }, selection: $filters.city) }
      }
      .padding(.horizontal, 20)
      .padding(.vertical, 2)
    }
  }
  
  private func toggle(_ title: LocalizedStringResource, icon: ImageResource, isOn: Binding<Bool>) -> some View
  {
    Button { isOn.wrappedValue.toggle() } label: { SketchChip(title: title, icon: icon, isOn: isOn.wrappedValue) }
      .buttonStyle(.plain)
      .accessibilityAddTraits(isOn.wrappedValue ? .isSelected : [])
  }
  
  private func menu<Option: Hashable>(_ name: LocalizedStringResource, all: LocalizedStringResource, options: [Option], title: @escaping (Option) -> LocalizedStringResource, selection: Binding<Option?>) -> some View
  {
    Menu
    {
      Picker(name, selection: selection)
      {
        Text(all).tag(Option?.none)
        ForEach(options, id: \.self) { Text(title($0)).tag(Option?.some($0)) }
      }
    }
    label: { SketchChip(title: selection.wrappedValue.map(title) ?? name, icon: .icnChevronDown, isOn: selection.wrappedValue != nil) }
  }
}


// MARK: - Preview
#Preview { PreviewBox { DogFilterBar(filters: .constant(DogFilters(onlyAvailable: true)), dogs: PreviewData.dogs) } }

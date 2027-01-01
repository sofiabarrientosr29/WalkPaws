import SwiftUI

/// Todos los perros de un refugio, con buscador y filtros.
struct ShelterDogsScreen: View
{
  @StateObject var viewModel: ShelterDogsViewModel
  
  
  // MARK: - Init
  init(shelter: Shelter, dogs: [Dog])
  {
    _viewModel = StateObject(wrappedValue: ShelterDogsViewModel(shelter: shelter, dogs: dogs))
  }
  
  
  // MARK: - Body
  var body: some View
  {
    BaseScreen(viewModel.uiState)
    {
      ShelterDogsView(state: viewModel.state, onRefresh: viewModel.load, onDog: viewModel.open)
    }
  }
}


struct ShelterDogsView: View
{
  @ObservedObject var state: ShelterDogsState
  var onRefresh: () async -> Void = {}
  var onDog: (Dog) -> Void = { _ in }
  
  
  // MARK: - Body
  var body: some View
  {
    let dogs = state.visibleDogs
    
    return ScrollView
    {
      VStack(alignment: .leading, spacing: 16)
      {
        VStack(alignment: .leading, spacing: 2)
        {
          Text(.dogsOfShelter).style(Styles.title3).accessibilityAddTraits(.isHeader)
          Text(state.shelter.name).style(Styles.text1)
        }
        .padding(.horizontal, 20)
        
        SearchField(placeholder: .searchDogByName, text: $state.text).padding(.horizontal, 20)
        DogFilterBar(filters: $state.filters, dogs: state.dogs)
        
        Group
        {
          if dogs.isEmpty { empty }
          else
          {
            Text(dogs.count == 1 ? .oneDog : .dogsCount(dogs.count)).style(Styles.cellTitle)
            DogGrid(dogs: dogs, onDog: onDog)
          }
        }
        .padding(.horizontal, 20)
      }
      .padding(.top, 8)
      .padding(.bottom, 28)
    }
    .scrollDismissesKeyboard(.immediately)
    .refreshable { await onRefresh() }
    .detailScreen()
  }
  
  private var empty: some View
  {
    VStack(spacing: 14)
    {
      DoodleMessage(image: .dogSearch, title: .noScentHere, message: .tryAnotherSearch)
      
      if !state.filters.isEmpty
      {
        Button(.clearFilters) { state.filters = DogFilters() }
          .style(Styles.button)
          .underline()
      }
    }
    .frame(maxWidth: .infinity)
    .padding(.top, 24)
  }
}


// MARK: - Preview
#Preview { ShelterDogsView(state: PreviewData.shelterDogs) }

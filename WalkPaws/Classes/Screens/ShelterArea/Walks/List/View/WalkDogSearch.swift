import SwiftUI

/// Busca un perro por su nombre. Las sugerencias salen debajo y, al elegir una, solo quedan sus paseos.
struct WalkDogSearch: View
{
    @ObservedObject var state: ShelterWalksState
    
    @FocusState private var isFocused: Bool
    
    var body: some View
    {
        VStack(spacing: 10)
        {
            SearchField(placeholder: .searchDogByName, text: $state.query)
                .focused($isFocused)
                .onChange(of: state.query) { if state.query != state.dogId.flatMap(state.store.dog)?.name { state.dogId = nil } }
            
            if !state.suggestions.isEmpty
            {
                VStack(spacing: 0) { ForEach(state.suggestions.prefix(6)) { row($0) } }
                    .padding(.vertical, 6)
                    .sketchCard(lineWidth: 1.4, seed: 19)
            }
            else if state.dogId == nil, !state.query.trimmed.isEmpty
            {
                Text(.noDogWithThatName).style(Styles.detail1).frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
    
    private func row(_ dog: Dog) -> some View
    {
        Button { select(dog) } label:
        {
            HStack(spacing: 12)
            {
                DogPortrait(dog: dog, size: 40)
                
                VStack(alignment: .leading, spacing: 0)
                {
                    Text(dog.name).style(Styles.cellTitleSmall)
                    Text(dog.breed).style(Styles.date)
                }
                .lineLimit(1)
                
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
    
    private func select(_ dog: Dog)
    {
        state.dogId = dog.id
        state.query = dog.name
        isFocused = false
    }
}

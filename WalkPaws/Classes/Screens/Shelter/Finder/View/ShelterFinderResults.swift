import MapKit
import SwiftUI

struct ShelterFinderResults: View
{
    @ObservedObject var state: ShelterFinderState
    let matches: [Shelter]
    let onSelect: (Shelter) -> Void
    
    var body: some View
    {
        if state.shelters.isEmpty
        {
            Group
            {
                if state.hasLoaded { hint(.sheltersNotLoadedRetry) }
                else { ProgressView().tint(Colors.darkGreen) }
            }
            .frame(maxWidth: .infinity, minHeight: 100)
        }
        else if matches.isEmpty
        {
            VStack(spacing: 14)
            {
                DoodleMessage(image: .dogSearch, title: .noScentHere, message: .tryAnotherSearch)
                
                if !state.filters.isEmpty { textButton(.clearFilters) { state.filters = ShelterFilters() } }
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 12)
        }
        else if state.isSearching
        {
            title(matches.count == 1 ? .oneShelter : .sheltersCount(matches.count))
            rows(matches.prefix(state.limit))
            
            if matches.count > state.limit
            {
                textButton(.showMore) { state.limit += state.pageSize }.frame(maxWidth: .infinity)
            }
        }
        // Sin buscar nada no se enseñan todos: podrían ser muchísimos.
        else if state.manager.location != nil
        {
            title(.closestToYou)
            rows(matches.prefix(3))
        }
        else
        {
            hint(.searchOrTapMap).frame(maxWidth: .infinity)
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
    
    private func title(_ text: LocalizedStringResource) -> some View
    {
        Text(text).style(Styles.cellTitle).accessibilityAddTraits(.isHeader)
    }
    
    private func hint(_ text: LocalizedStringResource) -> some View
    {
        Text(text)
            .style(Styles.detail1)
            .multilineTextAlignment(.center)
    }
    
    private func textButton(_ title: LocalizedStringResource, action: @escaping () -> Void) -> some View
    {
        Button(title, action: action)
            .style(Styles.button)
            .underline()
    }
    
    private func row(_ shelter: Shelter) -> some View
    {
        let isNear = state.manager.isNear(shelter)
        let dogs = shelter.dogsCount ?? 0
        
        return HStack(spacing: 12)
        {
            ShelterPhoto(url: shelter.profileImageUrl)
                .frame(width: 58, height: 58)
                .clipShape(SketchShape(radius: 14, seed: 8))
            
            VStack(alignment: .leading, spacing: 3)
            {
                Text(shelter.name).style(Styles.cellTitleSmall)
                
                Text(verbatim: "\(shelter.city) · \(tr(dogs == 1 ? .oneDog : .dogsCount(dogs)))")
                    .style(Styles.detail3)
            }
            .lineLimit(1)
            
            Spacer(minLength: 0)
            
            if let distance = state.manager.distance(to: shelter)
            {
                Text(isNear ? tr(.youreHere) : distance.distanceText)
                    .style(Styles.tag)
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
}

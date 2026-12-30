import SwiftUI

/// Un paseo: el mapa con el recorrido, los kilómetros, el tiempo y quién lo hizo.
struct WalkDetailScreen: View
{
    @StateObject var viewModel: WalkDetailViewModel
    
    
    // MARK: - Init
    init(walk: Walk, walker: PublicProfile? = nil, isOngoing: Bool = false)
    {
        _viewModel = StateObject(wrappedValue: WalkDetailViewModel(walk: walk, walker: walker, isOngoing: isOngoing))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            WalkDetailView(
                state: viewModel.state,
                onDog: viewModel.openDog,
                onProfile: viewModel.openProfile
            )
        }
        .task { await viewModel.loadRoute() }
    }
}


struct WalkDetailView: View
{
    @ObservedObject var state: WalkDetailState
    var onDog: () -> Void = {}
    var onProfile: (PublicProfile) -> Void = { _ in }
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 20)
            {
                VStack(alignment: .leading, spacing: 2)
                {
                    Text(.theWalk).style(Styles.title3).accessibilityAddTraits(.isHeader)
                    Text(state.walk.startedAt, format: .dateTime.weekday(.wide).day().month(.wide).year()).style(Styles.text2)
                }
                
                map
                facts
                
                if let walker = state.walker
                {
                    DetailSection(title: .walkedBy)
                    {
                        row(walker.name, walker.city, action: { onProfile(walker) }) { UserAvatar(name: walker.name, url: state.avatarURL, size: 52) }
                    }
                }
                
                if let dog = state.walk.dog
                {
                    DetailSection(title: .dog)
                    {
                        row(dog.name, dog.breed, action: onDog) { DogPortrait(dog: dog, size: 52) }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .detailScreen()
    }
    
    // MARK: - Sections
    @ViewBuilder
    private var map: some View
    {
        if let route = state.route, route.count > 1
        {
            RouteMap(route: route, shelter: state.walk.shelter, height: 300)
        }
        else if state.route == nil, !state.hasError
        {
            ProgressView().tint(Colors.darkGreen).frame(maxWidth: .infinity, minHeight: 300)
        }
        else
        {
            Text(state.hasError ? .routeNotLoaded : state.isOngoing ? .routeWhenFinished : .routeNotSaved)
                .style(Styles.detail1)
                .multilineTextAlignment(.center)
                .padding(20)
                .frame(maxWidth: .infinity, minHeight: 110)
                .sketchCard(fill: Colors.superLightGreen, seed: 14)
        }
    }
    
    private var facts: some View
    {
        VStack(spacing: 12)
        {
            if state.isOngoing { Text(.walkingSince(Date.now.timeIntervalSince(state.walk.startedAt).durationText)).style(Styles.message) }
            else if state.walk.endedAt == nil { Text(.theEndWasntRecorded).style(Styles.detail2) }
            else
            {
                HStack(spacing: 0)
                {
                    StatValue(value: (Double(state.walk.distance) / 1000).formatted(.number.precision(.fractionLength(2)).locale(LanguageManager.shared.locale)), title: .kilometres)
                    StatValue(value: state.walk.duration.durationText, title: .time)
                    if state.walk.points > 0 { StatValue(value: "+\(state.walk.points)", title: .pointsUnit) }
                }
            }
            
            HStack(spacing: 6)
            {
                Image(.icnClock).iconSize(17).foregroundStyle(Colors.orange).accessibilityHidden(true)
                Text(verbatim: state.walk.endedAt.map { "\(state.walk.startedAt.hourText) – \($0.hourText)" } ?? state.walk.startedAt.hourText).style(Styles.message)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .sketchCard(fill: Colors.softYellow, seed: 27)
    }
    
    private func row(_ title: String, _ detail: String?, action: @escaping () -> Void, @ViewBuilder photo: () -> some View) -> some View
    {
        Button(action: action)
        {
            HStack(spacing: 12)
            {
                photo()
                
                VStack(alignment: .leading, spacing: 1)
                {
                    Text(title).style(Styles.cellTitle)
                    if let detail { Text(detail).style(Styles.detail3) }
                }
                .lineLimit(1)
                
                Spacer(minLength: 0)
                Image(.icnChevronRight).iconSize(18).foregroundStyle(Colors.green).accessibilityHidden(true)
            }
            .padding(12)
            .sketchCard(seed: UInt64(title.count + 20))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
}


// MARK: - Preview
#Preview { WalkDetailView(state: WalkDetailState()) }

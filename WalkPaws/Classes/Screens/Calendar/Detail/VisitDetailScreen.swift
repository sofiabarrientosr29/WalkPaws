import SwiftUI

/// Ficha de una visita. Quien la propone puede cancelarla y el refugio, responder.
struct VisitDetailScreen: View
{
    @StateObject var viewModel: VisitDetailViewModel
    
    
    // MARK: - Init
    init(visit: Visit)
    {
        _viewModel = StateObject(wrappedValue: VisitDetailViewModel(visit: visit))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            VisitDetailView(
                state: viewModel.state,
                onProfile: viewModel.openProfile,
                onShelter: viewModel.openShelter,
                onDog: viewModel.openDog,
                onAccept: viewModel.accept,
                onReject: viewModel.confirmReject,
                onCancel: viewModel.confirmCancel
            )
        }
    }
}


struct VisitDetailView: View
{
    @ObservedObject var state: VisitDetailState
    var onProfile: (PublicProfile) -> Void = { _ in }
    var onShelter: (Shelter) -> Void = { _ in }
    var onDog: (Dog?, Shelter?) -> Void = { _, _ in }
    var onAccept: () -> Void = {}
    var onReject: () -> Void = {}
    var onCancel: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 20)
            {
                VStack(alignment: .leading, spacing: 8)
                {
                    HStack(alignment: .top)
                    {
                        Text(state.visit.dayText).font(Fonts.hand(26)).foregroundStyle(Colors.darkGreen).accessibilityAddTraits(.isHeader)
                        Spacer(minLength: 8)
                        VisitBadge(visit: state.visit).padding(.top, 6)
                    }
                    
                    Label(state.visit.hoursText, systemImage: "clock").font(Fonts.Manrope.bold(17)).foregroundStyle(Colors.green)
                }
                .padding(16)
                .sketchCard(fill: state.visit.status == .accepted ? Colors.leaf : state.visit.isOpen ? Colors.softYellow : .white, seed: 22)
                
                if state.store.isShelter
                {
                    link(.whosComing, state.visitor?.name ?? tr(.walker), detail: state.visitor?.city) { UserAvatar(name: state.visitor?.name ?? "?", url: state.visitor?.avatarPath.flatMap { state.store.avatarURLs[$0] }, size: 48) } action: { if let visitor = state.visitor { onProfile(visitor) } }
                }
                else if let shelter = state.visit.shelter
                {
                    link(.shelter, shelter.name, detail: "\(shelter.address), \(shelter.city)") { ShelterPhoto(url: shelter.profileImageUrl ?? shelter.bannerImageUrl).frame(width: 48, height: 48).clipShape(SketchShape(radius: 14, seed: 5)) } action: { onShelter(shelter) }
                }
                
                if let dog = state.visit.dog
                {
                    link(.dog, dog.name, detail: dog.breed) { DogPortrait(dog: dog, size: 48) } action: { onDog(dog, state.visit.shelter) }
                }
                else { text(.dog, tr(.whicheverTheShelterPicks)) }
                
                if let note = state.visit.note { text(.message, note) }
                if let answer = state.visit.answer { text(.sheltersReply, answer) }
                
                if state.visit.canChange { if state.store.isShelter { shelterActions } else { userActions } }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .scrollDismissesKeyboard(.interactively)
        .detailScreen()
    }
    
    // MARK: - Datos
    private func text(_ title: LocalizedStringResource, _ value: String) -> some View
    {
        DetailSection(title: title) { Text(value).style(Styles.text1) }
    }
    
    private func link(_ title: LocalizedStringResource, _ name: String, detail: String?, @ViewBuilder image: () -> some View, action: @escaping () -> Void) -> some View
    {
        DetailSection(title: title)
        {
            Button(action: action)
            {
                HStack(spacing: 12)
                {
                    image()
                    
                    VStack(alignment: .leading, spacing: 1)
                    {
                        Text(name).style(Styles.cellTitle)
                        if let detail { Text(detail).style(Styles.detail2) }
                    }
                    .multilineTextAlignment(.leading)
                    
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").font(.system(size: 14, weight: .bold)).foregroundStyle(Colors.darkGreen)
                }
                .padding(12)
                .sketchCard(seed: UInt64(name.count + 14))
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
    }
    
    // MARK: - Acciones
    private var userActions: some View
    {
        VStack(spacing: 18)
        {
            if state.visit.status == .accepted, let url = state.visit.shelter?.directionsURL
            {
                Link(destination: url)
                {
                    Label(.directions, systemImage: "map")
                        .style(Styles.button)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .sketchCard(fill: Colors.leaf, seed: 11)
                }
            }
            
            secondary(.cancelVisit, action: onCancel)
        }
    }
    
    private var shelterActions: some View
    {
        VStack(alignment: .leading, spacing: 18)
        {
            FormField(title: .yourReplyOptional)
            {
                SketchTextArea(placeholder: .visitAnswerExample, text: $state.answer, limit: 200, lines: 2...5)
            }
            
            if state.visit.status == .pending { PrimaryButton(title: .acceptVisit, isLoading: state.isWorking) { onAccept() } }
            
            secondary(state.visit.status == .pending ? .decline : .callOffVisit, action: onReject)
        }
    }
    
    private func secondary(_ title: LocalizedStringResource, action: @escaping () -> Void) -> some View
    {
        Button(title, action: action)
            .style(Styles.link)
            .underline()
            .disabled(state.isWorking)
            .frame(maxWidth: .infinity)
    }
}


// MARK: - Preview
#Preview { VisitDetailView(state: VisitDetailState()) }

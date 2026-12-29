import SwiftUI

struct WalkSummaryScreen: View
{
    @StateObject var viewModel: WalkSummaryViewModel
    
    
    // MARK: - Init
    init(summary: WalkManager.Summary, onClose: @escaping () -> Void)
    {
        _viewModel = StateObject(wrappedValue: WalkSummaryViewModel(summary: summary, onClose: onClose))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            WalkSummaryView(
                state: viewModel.state,
                onPost: viewModel.post,
                onReview: viewModel.review,
                onClose: viewModel.close
            )
        }
        .onFirstAppear { viewModel.offerPost() }
    }
}


struct WalkSummaryView: View
{
    @ObservedObject var state: WalkSummaryState
    var onPost: () -> Void = {}
    var onReview: () -> Void = {}
    var onClose: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            VStack(spacing: 18)
            {
                DogPortrait(dog: state.summary.dog, size: 150)
                    .padding(.top, 6)
                
                VStack(spacing: 2)
                {
                    Text(.greatWalk)
                        .style(Styles.title1)
                        .accessibilityAddTraits(.isHeader)
                    
                    Text(.walkSaved(state.summary.dog.name))
                        .style(Styles.text1)
                }
                
                HStack(spacing: 12)
                {
                    stat(state.duration, .time, fill: Colors.superLightGreen)
                    stat((Double(state.summary.walk.distance) / 1000).formatted(.number.precision(.fractionLength(2)).locale(LanguageManager.shared.locale)), .kilometres, fill: Colors.softOrange)
                    stat("+\(state.summary.walk.points)", .pointsTitle, fill: Colors.softYellow)
                }
                
                if state.summary.route.count > 1
                {
                    RouteMap(route: state.summary.route, shelter: state.summary.shelter)
                }
                
                if state.hasPosted
                {
                    Label(.postedOnSocial, systemImage: "checkmark.circle.fill")
                        .font(Fonts.Manrope.bold(15))
                        .foregroundStyle(Colors.green)
                }
                else
                {
                    Button(action: onPost)
                    {
                        Label(.postThisWalk, systemImage: "camera.fill")
                            .style(Styles.value)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .sketchCard(fill: Colors.softYellow, seed: 19)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                }
                
                PrimaryButton(title: .done, action: onClose)
                
                Button(.leaveReviewOf(state.summary.dog.name), action: onReview)
                    .style(Styles.button)
                    .underline()
            }
            .padding(20)
        }
    }
    
    private func stat(_ value: String, _ title: LocalizedStringResource, fill: Color) -> some View
    {
        VStack(spacing: 0)
        {
            Text(value)
                .style(Styles.number)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            
            Text(title).style(Styles.text5)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .padding(.horizontal, 6)
        .sketchCard(fill: fill, seed: UInt64(title.key.count + 60))
        .accessibilityElement(children: .combine)
    }
}

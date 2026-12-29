import SwiftUI

/// Aviso antes de crear una cuenta de refugio, para que nadie la pida por error.
struct ShelterInfoScreen: View
{
    @StateObject var viewModel = ShelterInfoViewModel()
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            ShelterInfoView(
                state: viewModel.state,
                onContinue: viewModel.next,
                onUser: viewModel.registerUser
            )
        }
    }
}


struct ShelterInfoView: View
{
    @ObservedObject var state: ShelterInfoState
    var onContinue: () -> Void = {}
    var onUser: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        AuthScaffold(title: .shelterAccount, description: Text(.shelterInfoSubtitle), drawing: .hero)
        {
            VStack(spacing: 18)
            {
                VStack(alignment: .leading, spacing: 14)
                {
                    Text(.haveReady).style(Styles.card)
                    item(.entityTaxId, icon: "number")
                    item(.proofDocument, icon: "doc.text")
                    item(.pickupAddress, icon: "mappin.and.ellipse")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
                .sketchCard(seed: 27)
                
                Button { state.isConfirmed.toggle() } label:
                {
                    HStack(alignment: .top, spacing: 10)
                    {
                        Image(state.isConfirmed ? "icn_square_fill" : "icn_square_empty").resizable().scaledToFit().frame(width: 24, height: 24)
                        
                        Text(.representShelter)
                            .style(Styles.button)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .multilineTextAlignment(.leading)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(state.isConfirmed ? .isSelected : [])
                
                PrimaryButton(title: .next, action: onContinue)
                
                Button(.notAShelter, action: onUser)
                    .style(Styles.button)
                    .underline()
                    .frame(minHeight: 40)
            }
        }
    }
    
    private func item(_ text: LocalizedStringResource, icon: String) -> some View
    {
        HStack(alignment: .top, spacing: 12)
        {
            Image(systemName: icon).font(.system(size: 16, weight: .semibold)).foregroundStyle(Colors.orange).frame(width: 24).accessibilityHidden(true)
            Text(text).style(Styles.text2)
        }
        .multilineTextAlignment(.leading)
    }
}


// MARK: - Preview
#Preview { ShelterInfoView(state: ShelterInfoState()) }

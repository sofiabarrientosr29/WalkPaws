import SwiftUI

/// Primera pantalla: se elige cómo participar o se entra con una cuenta.
struct IntroScreen: View
{
    @StateObject var viewModel = IntroViewModel()
    
    
    // MARK: - Body
    var body: some View
    {
        NavigationContainer
        {
            BaseScreen(viewModel.uiState)
            {
                IntroView(
                    onUser: viewModel.registerUser,
                    onShelter: viewModel.registerShelter,
                    onLogin: viewModel.login
                )
            }
        }
    }
}


struct IntroView: View
{
    var onUser: () -> Void = {}
    var onShelter: () -> Void = {}
    var onLogin: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        VStack(spacing: 0)
        {
            Spacer()
            
            DoodleArt(.dogSit).frame(height: 150)
            
            Text(.whoAreYou)
                .font(Fonts.hand(34))
                .foregroundStyle(Colors.darkGreen)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 14)
            
            VStack(spacing: 14)
            {
                option(.wantToWalkDogs, color: Colors.beis, fill: Colors.darkGreen, seed: 12, action: onUser)
                option(.wereAShelter, color: Colors.darkGreen, fill: .white, seed: 34, action: onShelter)
            }
            .padding(.top, 28)
            
            Spacer()
            Spacer()
            
            Button(action: onLogin)
            {
                Text("\(Text(.alreadyHaveAccount)) \(Text(.logIn).font(Fonts.Manrope.bold(16)).underline())")
                    .font(Fonts.Manrope.medium(16))
                    .foregroundStyle(Colors.darkGreen)
                    .frame(minHeight: 50)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 28)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Colors.beis)
    }
    
    private func option(_ title: LocalizedStringResource, color: Color, fill: Color, seed: UInt64, action: @escaping () -> Void) -> some View
    {
        Button(action: action)
        {
            Text(title)
                .font(Fonts.hand(20))
                .foregroundStyle(color)
                .frame(maxWidth: .infinity)
                .frame(height: 60)
                .sketchCard(fill: fill, stroke: Colors.darkGreen, radius: 20, seed: seed, offset: 0)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}


// MARK: - Preview
#Preview { IntroView() }

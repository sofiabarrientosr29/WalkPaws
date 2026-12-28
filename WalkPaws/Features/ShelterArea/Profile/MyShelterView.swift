import SwiftUI

/// Ficha del refugio y ajustes.
struct MyShelterView: View
{
    @Environment(ShelterStore.self) private var store
    @Environment(Router.self) private var router
    
    var body: some View
    {
        if let shelter = store.shelter
        {
            VStack(spacing: 18)
            {
                ShelterPhoto(url: shelter.banner_image_url ?? shelter.profile_image_url)
                    .frame(height: 170)
                    .clipShape(SketchShape(radius: 22, seed: 14))
                    .overlay { SketchShape(radius: 22, seed: 14).stroke(Colors.darkGreen, lineWidth: 2) }
                
                VStack(spacing: 4)
                {
                    Text(shelter.name).font(Fonts.hand(28)).foregroundStyle(Colors.darkGreen).accessibilityAddTraits(.isHeader)
                    Text("\(shelter.address), \(shelter.city)").font(Fonts.Manrope.medium(14)).foregroundStyle(Colors.gray)
                    
                    Label("Refugio verificado", systemImage: "checkmark.seal.fill")
                        .font(Fonts.Manrope.bold(14))
                        .foregroundStyle(Colors.green)
                        .padding(.top, 4)
                }
                .multilineTextAlignment(.center)
                
                button(tr("Editar información"), icon: "pencil", fill: Colors.softYellow) { router.open { EditShelterView(shelter: shelter) } }
                button(tr("Ver como la ven los demás"), icon: "eye", fill: .white) { router.open(shelter) }
                button(tr("Donaciones y facturas"), icon: "gift.fill", fill: .white) { router.open { ShelterDonationsView() } }
                
                LanguageRow().padding(16).sketchCard(seed: 47)
                LogoutButton().padding(.top, 8)
            }
        }
    }
    
    private func button(_ title: String, icon: String, fill: Color, action: @escaping () -> Void) -> some View
    {
        Button(action: action)
        {
            Label(title, systemImage: icon)
                .font(Fonts.Manrope.bold(16))
                .foregroundStyle(Colors.darkGreen)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .sketchCard(fill: fill, seed: UInt64(title.count))
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

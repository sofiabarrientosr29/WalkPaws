import SwiftUI

/// Aviso antes de crear una cuenta de refugio, para que nadie la pida por error.
struct ShelterInfoView: View
{
    let onContinue: () -> Void
    let onUser: () -> Void
    
    @State private var isConfirmed = false
    @State private var alert: AppAlert?
    
    var body: some View
    {
        AuthScaffold(title: tr("Cuenta de refugio"), description: Text("Solo para refugios y protectoras. Revisamos cada solicitud antes de activarla."), drawing: .hero)
        {
            VStack(spacing: 18)
            {
                VStack(alignment: .leading, spacing: 14)
                {
                    Text("Ten a mano").font(Fonts.hand(20)).foregroundStyle(Colors.darkGreen)
                    item(tr("El CIF de la entidad"), icon: "number")
                    item(tr("Un documento que la acredite (estatutos, registro o licencia)"), icon: "doc.text")
                    item(tr("La dirección donde se recoge a los perros"), icon: "mappin.and.ellipse")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
                .sketchCard(seed: 27)
                
                Button { isConfirmed.toggle() } label:
                {
                    HStack(alignment: .top, spacing: 10)
                    {
                        Image(isConfirmed ? "icn_square_fill" : "icn_square_empty").resizable().scaledToFit().frame(width: 24, height: 24)
                        
                        Text("Represento a un refugio o protectora de animales")
                            .font(Fonts.Manrope.bold(15))
                            .foregroundStyle(Colors.darkGreen)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .multilineTextAlignment(.leading)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isConfirmed ? .isSelected : [])
                
                PrimaryButton(title: tr("Continuar"))
                {
                    if isConfirmed { onContinue() }
                    else
                    {
                        alert = .confirm(tr("¿Eres un refugio?"), message: tr("Si quieres pasear perros, tu cuenta es la de usuario. Si representas a un refugio, marca la casilla para seguir."), accept: tr("Quiero pasear perros"), action: onUser)
                    }
                }
                
                Button("No soy un refugio, quiero pasear perros", action: onUser)
                    .font(Fonts.Manrope.bold(15))
                    .foregroundStyle(Colors.darkGreen)
                    .underline()
                    .frame(minHeight: 40)
            }
        }
        .appAlert($alert)
    }
    
    private func item(_ text: String, icon: String) -> some View
    {
        HStack(alignment: .top, spacing: 12)
        {
            Image(systemName: icon).font(.system(size: 16, weight: .semibold)).foregroundStyle(Colors.orange).frame(width: 24).accessibilityHidden(true)
            Text(text).font(Fonts.Manrope.medium(15)).foregroundStyle(Colors.green)
        }
        .multilineTextAlignment(.leading)
    }
}

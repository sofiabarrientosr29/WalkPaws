import SwiftUI

struct ManagedDogsView: View
{
    private enum Filter: CaseIterable
    {
        case all, waiting, operation, resting
        
        var title: String
        {
            switch self
            {
            case .all: tr("Todos")
            case .waiting: tr("Necesitan salir")
            case .operation: tr("Con operación")
            case .resting: tr("No pasean")
            }
        }
    }
    
    @Environment(ShelterStore.self) private var store
    @Environment(Router.self) private var router
    
    @State private var filter = Filter.all
    
    private var dogs: [Dog]
    {
        switch filter
        {
        case .all: store.dogs
        case .waiting: store.waitingDogs
        case .operation: store.dogs.filter { $0.operation_cost != nil }
        case .resting: store.dogs.filter { $0.status != .available }
        }
    }
    
    var body: some View
    {
        VStack(alignment: .leading, spacing: 14)
        {
            HStack
            {
                Text("Mis perros").font(Fonts.hand(28)).foregroundStyle(Colors.darkGreen).accessibilityAddTraits(.isHeader)
                Spacer()
                Button { router.open { DogEditorView(dog: nil) } } label: { CircleIcon(systemName: "plus", fill: Colors.softYellow) }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Añadir perro")
            }
            
            ScrollView(.horizontal, showsIndicators: false)
            {
                HStack(spacing: 10)
                {
                    ForEach(Filter.allCases, id: \.self)
                    {
                        item in
                        Button { filter = item } label: { SketchChip(title: item.title, isOn: filter == item) }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(filter == item ? .isSelected : [])
                    }
                }
                .padding(.vertical, 2)
            }
            .scrollClipDisabled()
            
            if dogs.isEmpty
            {
                DoodleMessage(image: .dogSit, title: store.dogs.isEmpty ? tr("Añade a tu primer perro") : tr("Ninguno por ahora"), message: store.dogs.isEmpty ? tr("Los paseadores podrán conocerlo y sacarlo a pasear.") : tr("Prueba con otro filtro."))
                    .frame(maxWidth: .infinity)
                    .padding(.top, 20)
            }
            
            ForEach(dogs)
            {
                dog in
                Button { router.open { ManagedDogView(dogId: dog.id) } } label: { ManagedDogRow(dog: dog) }
                    .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

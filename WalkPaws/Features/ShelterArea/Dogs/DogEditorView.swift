import PhotosUI
import SwiftUI

/// Añadir un perro o cambiar sus datos.
struct DogEditorView: View
{
    let dog: Dog?
    
    @Environment(ShelterStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    
    @State private var draft: DogDraft
    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var isLoadingPhotos = false
    @State private var hasChanges = false
    @State private var isSaving = false
    @State private var alert: AppAlert?
    
    init(dog: Dog?)
    {
        self.dog = dog
        _draft = State(initialValue: DogDraft(dog))
    }
    
    /// Con donaciones o con la factura sin entregar, Supabase no deja cambiar la operación.
    private var isOperationLocked: Bool
    {
        guard let dog, dog.operation_cost != nil else { return false }
        if dog.operation_collected_at != nil { return store.pendingInvoices.contains { $0.dog_id == dog.id } }
        return dog.operation_raised > 0
    }
    
    /// La anterior está cobrada y justificada: se puede empezar otra.
    private var isOperationClosed: Bool { dog?.operation_collected_at != nil && !isOperationLocked }
    
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 22)
            {
                Text(dog == nil ? "Nuevo perro" : "Editar perro")
                    .font(Fonts.hand(28))
                    .foregroundStyle(Colors.darkGreen)
                    .accessibilityAddTraits(.isHeader)
                
                photos
                basics
                character
                status
                operation
                
                PrimaryButton(title: dog == nil ? tr("Añadir perro") : tr("Guardar"), isLoading: isSaving, action: save)
                    .disabled(isLoadingPhotos)
            }
            .disabled(isSaving)
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .scrollDismissesKeyboard(.interactively)
        .detailScreen(canSwipeBack: !isSaving && !hasChanges, onBack: close)
        .appAlert($alert)
        .onChange(of: draft.values) { hasChanges = true }
        .onChange(of: draft.photos.map(\.id)) { hasChanges = true }
        .task(id: pickerItems) { await loadPhotos() }
    }
    
    // MARK: - Photos
    private var photos: some View
    {
        FormField(title: tr("Fotos (la primera es la principal)"))
        {
            ScrollView(.horizontal, showsIndicators: false)
            {
                HStack(spacing: 12)
                {
                    if draft.photos.count < DogDraft.maxPhotos
                    {
                        PhotosPicker(selection: $pickerItems, maxSelectionCount: DogDraft.maxPhotos - draft.photos.count, matching: .images)
                        {
                            VStack(spacing: 6)
                            {
                                if isLoadingPhotos { ProgressView().tint(Colors.darkGreen) }
                                else { Image(systemName: "camera.fill").font(.system(size: 24)) }
                                Text("Añadir").font(Fonts.Manrope.bold(13))
                            }
                            .foregroundStyle(Colors.darkGreen)
                            .frame(width: 104, height: 104)
                            .sketchCard(fill: Colors.softYellow, seed: 17)
                            .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        .disabled(isLoadingPhotos)
                    }
                    
                    ForEach(draft.photos) { photo in thumbnail(photo) }
                }
                .padding(4)
            }
            .scrollClipDisabled()
        }
    }
    
    private func thumbnail(_ photo: DogDraft.Photo) -> some View
    {
        Colors.leaf
            .overlay
            {
                switch photo.source
                {
                case .saved(let url):
                    AsyncImage(url: URL(string: url)) { $0.resizable().scaledToFill() } placeholder: { ProgressView() }
                case .new(let data):
                    if let image = UIImage(data: data) { Image(uiImage: image).resizable().scaledToFill() }
                }
            }
            .frame(width: 104, height: 104)
            .clipShape(SketchShape(radius: 18, seed: 9))
            .overlay { SketchShape(radius: 18, seed: 9).stroke(Colors.darkGreen, lineWidth: 1.8) }
            .overlay(alignment: .topTrailing)
            {
                Button { draft.photos.removeAll { $0.id == photo.id } } label:
                {
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Colors.beis)
                        .frame(width: 26, height: 26)
                        .background(Colors.darkGreen, in: .circle)
                        .padding(5)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Quitar foto")
            }
            .onTapGesture
            {
                // Tocar una foto la pone la primera.
                guard let index = draft.photos.firstIndex(where: { $0.id == photo.id }) else { return }
                withAnimation { draft.photos.insert(draft.photos.remove(at: index), at: 0) }
            }
    }
    
    // MARK: - Fields
    private var basics: some View
    {
        VStack(alignment: .leading, spacing: 16)
        {
            FormField(title: tr("Nombre")) { AppTextField(placeholder: tr("Nombre"), icon: "icn_paw_darkGreen", text: $draft.name) }
            FormField(title: tr("Raza")) { AppTextField(placeholder: tr("Mestizo, Labrador..."), icon: "icn_paw_darkGreen", text: $draft.breed) }
            FormField(title: tr("Sexo")) { ChipPicker(options: Dog.Sex.allCases, title: \.title, selection: $draft.sex) }
            
            VStack(spacing: 10)
            {
                Toggle(isOn: $draft.knowsBirthDate) { Text("Sé su fecha de nacimiento, aunque sea aproximada").font(Fonts.Manrope.bold(14)).foregroundStyle(Colors.green) }
                    .tint(Colors.orange)
                
                if draft.knowsBirthDate
                {
                    DatePicker("Fecha de nacimiento", selection: $draft.birthDate, in: ...Date.now, displayedComponents: .date)
                        .font(Fonts.Manrope.medium(15))
                        .foregroundStyle(Colors.darkGreen)
                        .tint(Colors.orange)
                        .environment(\.locale, AppLanguage.shared.locale)
                        .environment(\.timeZone, .gmt)
                }
            }
            
            FormField(title: tr("Tamaño")) { ChipPicker(options: Dog.Size.allCases, title: \.title, selection: $draft.size) }
            FormField(title: tr("Energía")) { ChipPicker(options: Dog.Energy.allCases, title: \.title, selection: $draft.energy) }
            FormField(title: tr("Color del pelo")) { ChipPicker(options: Dog.Coat.allCases, title: \.title, selection: $draft.coat) }
        }
    }
    
    private var character: some View
    {
        VStack(alignment: .leading, spacing: 16)
        {
            FormField(title: tr("Carácter, separado por comas")) { SketchTextArea(placeholder: tr("Cariñoso, juguetón, tranquilo..."), text: $draft.personality, limit: 160, lines: 1...3) }
            FormField(title: tr("Su historia")) { SketchTextArea(placeholder: tr("Cuenta cómo es y qué le gusta"), text: $draft.description, limit: 1000, lines: 4...10) }
            FormField(title: tr("Consejos para el paseo")) { SketchTextArea(placeholder: tr("Tira al principio, no se lleva bien con gatos..."), text: $draft.walkTips, limit: 500, lines: 2...6) }
        }
    }
    
    private var status: some View
    {
        VStack(alignment: .leading, spacing: 16)
        {
            FormField(title: tr("¿Puede pasear?")) { ChipPicker(options: Dog.Status.allCases, title: \.title, selection: $draft.status) }
            
            if draft.status != .available
            {
                FormField(title: tr("Motivo")) { SketchTextArea(placeholder: tr("Se está recuperando de una herida..."), text: $draft.statusNote, limit: 200, lines: 1...4) }
            }
        }
    }
    
    private var operation: some View
    {
        VStack(alignment: .leading, spacing: 14)
        {
            Text("Operación").font(Fonts.hand(20)).foregroundStyle(Colors.darkGreen).accessibilityAddTraits(.isHeader)
            
            if isOperationLocked
            {
                Text("\(draft.operationTitle): \((dog?.operation_raised ?? 0).euros) de \((dog?.operation_cost ?? 0).euros). Ya ha recibido donaciones, así que no se puede cambiar.")
                    .font(Fonts.Manrope.medium(14))
                    .foregroundStyle(Colors.green)
            }
            else if isOperationClosed, draft.hasOperation, draft.operationTitle == dog?.operation_title
            {
                Text("\(draft.operationTitle): cobrada y con su factura entregada.")
                    .font(Fonts.Manrope.medium(14))
                    .foregroundStyle(Colors.green)
                
                Button("Cerrar y poder empezar otra") { draft.hasOperation = false; draft.operationTitle = ""; draft.operationCost = "" }
                    .font(Fonts.Manrope.bold(15))
                    .foregroundStyle(Colors.darkGreen)
                    .underline()
            }
            else
            {
                Toggle(isOn: $draft.hasOperation) { Text("Necesita dinero para una operación").font(Fonts.Manrope.bold(14)).foregroundStyle(Colors.green) }
                    .tint(Colors.orange)
                
                if draft.hasOperation
                {
                    FormField(title: tr("¿Qué necesita?")) { SketchTextArea(placeholder: tr("Operación de rodilla"), text: $draft.operationTitle, limit: 60, lines: 1...2) }
                    
                    FormField(title: tr("Coste en euros, sin decimales"))
                    {
                        TextField("200", text: $draft.operationCost, prompt: Text(verbatim: "200").foregroundStyle(Colors.lightGreyGreen))
                            .keyboardType(.numberPad)
                            .font(Fonts.hand(24))
                            .foregroundStyle(Colors.darkGreen)
                            .tint(Colors.orange)
                            .padding(14)
                            .sketchCard(seed: 53)
                            .onChange(of: draft.operationCost) { draft.operationCost = String(draft.operationCost.filter { "0123456789".contains($0) }.prefix(5)) }
                    }
                    
                    Text("Al llegar al 100 % podrás cobrarlo y tendrás 15 días para subir la factura. Con la primera donación, el coste ya no se puede cambiar.")
                        .font(Fonts.Manrope.regular(13))
                        .foregroundStyle(Colors.gray)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .sketchCard(fill: Colors.softOrange, seed: 41)
    }
    
    // MARK: - Actions
    private func close()
    {
        guard !isSaving else { return }
        
        if hasChanges { alert = .confirm(tr("¿Salir sin guardar?"), message: tr("Perderás los cambios."), accept: tr("Salir"), cancel: tr("Seguir editando"), isDestructive: true) { dismiss() } }
        else { dismiss() }
    }
    
    private func loadPhotos() async
    {
        guard !pickerItems.isEmpty else { return }
        
        isLoadingPhotos = true
        defer { isLoadingPhotos = false }
        
        var hasFailed = false
        
        for item in pickerItems
        {
            let data = try? await item.loadTransferable(type: Data.self)
            guard !Task.isCancelled else { return }
            
            if let data, let jpeg = ImageResizer.jpeg(from: data, maxSize: 1400)
            {
                if draft.photos.count < DogDraft.maxPhotos { draft.photos.append(DogDraft.Photo(source: .new(jpeg))) }
            }
            else { hasFailed = true }
        }
        
        pickerItems = []
        if hasFailed { alert = AppAlert(title: tr("Foto no disponible"), message: tr("No se pudo abrir esa foto. Prueba con otra.")) }
    }
    
    private func save()
    {
        guard let shelter = store.shelter else { return }
        
        guard !draft.name.trimmed.isEmpty, !draft.breed.trimmed.isEmpty else
        {
            alert = AppAlert(title: tr("Campos incompletos"), message: tr("Escribe al menos su nombre y su raza."))
            return
        }
        
        guard !draft.photos.isEmpty else
        {
            alert = AppAlert(title: tr("Falta una foto"), message: tr("Añade al menos una foto para que lo conozcan."))
            return
        }
        
        if draft.hasOperation, draft.operationTitle.trimmed.isEmpty || !(1...50_000).contains(draft.cost ?? 0)
        {
            alert = AppAlert(title: tr("Revisa la operación"), message: tr("Escribe qué necesita y un coste entre 1 y 50.000 €."))
            return
        }
        
        isSaving = true
        
        Task
        {
            defer { isSaving = false }
            
            do
            {
                try await ShelterAccountRequest.shared.saveDog(draft, dog: dog, shelterId: shelter.id)
                await store.load()
                dismiss()
            }
            catch
            {
                print("ERROR SAVE DOG:", error)
                alert = AppAlert(title: tr("No se pudo guardar"), message: ShelterAccountRequest.message(for: error))
            }
        }
    }
}

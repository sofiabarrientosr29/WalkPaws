import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

/// Elige una foto o un PDF.
struct DocumentButton: View
{
    @Binding var document: PickedDocument?
    
    @State private var isPickingPhoto = false
    @State private var isPickingFile = false
    @State private var photo: PhotosPickerItem?
    @State private var isLoading = false
    @State private var alert: AppAlert?
    
    var body: some View
    {
        Menu
        {
            Button("Elegir una foto", systemImage: "photo") { isPickingPhoto = true }
            Button("Elegir un PDF", systemImage: "doc") { isPickingFile = true }
        }
        label:
        {
            HStack(spacing: 12)
            {
                Group
                {
                    if isLoading { ProgressView().tint(Colors.darkGreen) }
                    else { Image(systemName: document == nil ? "paperclip" : "checkmark.circle.fill").font(.system(size: 20, weight: .semibold)).foregroundStyle(document == nil ? Colors.orange : Colors.green) }
                }
                .frame(width: 26)
                
                VStack(alignment: .leading, spacing: 1)
                {
                    Text(document?.name ?? tr("Adjuntar documento")).font(Fonts.Manrope.bold(15)).foregroundStyle(Colors.darkGreen).lineLimit(1)
                    Text(document == nil ? "Foto o PDF, hasta 10 MB" : "Toca para cambiarlo").font(Fonts.Manrope.medium(13)).foregroundStyle(Colors.gray)
                }
                
                Spacer(minLength: 0)
            }
            .padding(16)
            .sketchCard(fill: document == nil ? .white : Colors.leaf, lineWidth: 1.6, radius: 16, seed: 37, offset: 2)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .disabled(isLoading)
        .photosPicker(isPresented: $isPickingPhoto, selection: $photo, matching: .images)
        .fileImporter(isPresented: $isPickingFile, allowedContentTypes: [.pdf], onCompletion: loadFile)
        .task(id: photo) { await loadPhoto() }
        .appAlert($alert)
    }
    
    private func loadPhoto() async
    {
        guard let photo else { return }
        
        isLoading = true
        defer { isLoading = false }
        
        let data = try? await photo.loadTransferable(type: Data.self)
        guard !Task.isCancelled else { return }
        
        // A buen tamaño, para que se pueda leer.
        guard let data, let jpeg = ImageResizer.jpeg(from: data, maxSize: 2200) else { return showError() }
        document = PickedDocument(name: tr("Foto del documento"), kind: .jpeg, data: jpeg)
    }
    
    private func loadFile(_ result: Result<URL, Error>)
    {
        guard case .success(let url) = result else { return showError() }
        
        let hasAccess = url.startAccessingSecurityScopedResource()
        defer { if hasAccess { url.stopAccessingSecurityScopedResource() } }
        
        guard let data = try? Data(contentsOf: url), data.starts(with: Data("%PDF".utf8)) else { return showError() }
        
        guard data.count <= PickedDocument.maxBytes else
        {
            alert = AppAlert(title: tr("Archivo demasiado grande"), message: tr("Elige un PDF de menos de 10 MB."))
            return
        }
        
        document = PickedDocument(name: url.lastPathComponent, kind: .pdf, data: data)
    }
    
    private func showError()
    {
        alert = AppAlert(title: tr("Documento no disponible"), message: tr("No se pudo abrir. Prueba con otro."))
    }
}

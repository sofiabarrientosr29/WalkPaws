import PhotosUI
import SwiftUI

struct DogPhotosField: View
{
    @ObservedObject var state: DogEditorState
    
    var body: some View
    {
        let isLoading = state.isLoadingPhotos
        
        FormField(title: .photosFirstIsMain)
        {
            ScrollView(.horizontal, showsIndicators: false)
            {
                HStack(spacing: 12)
                {
                    if state.draft.photos.count < Constants.maxDogPhotos
                    {
                        PhotosPicker(selection: $state.pickerItems, maxSelectionCount: Constants.maxDogPhotos - state.draft.photos.count, matching: .images)
                        {
                            VStack(spacing: 6)
                            {
                                if isLoading { ProgressView().tint(Colors.darkGreen) }
                                else { Image(systemName: "camera.fill").font(.system(size: 24)) }
                                Text(.add).font(Fonts.Manrope.bold(13))
                            }
                            .foregroundStyle(Colors.darkGreen)
                            .frame(width: 104, height: 104)
                            .sketchCard(fill: Colors.softYellow, seed: 17)
                            .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        .disabled(state.isLoadingPhotos)
                    }
                    
                    ForEach(state.draft.photos) { photo in thumbnail(photo) }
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
                Button { state.draft.photos.removeAll { $0.id == photo.id } } label:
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
                .accessibilityLabel(.removePhoto)
            }
            .onTapGesture
            {
                // Tocar una foto la pone la primera.
                guard let index = state.draft.photos.firstIndex(where: { $0.id == photo.id }) else { return }
                withAnimation { state.draft.photos.insert(state.draft.photos.remove(at: index), at: 0) }
            }
    }
}

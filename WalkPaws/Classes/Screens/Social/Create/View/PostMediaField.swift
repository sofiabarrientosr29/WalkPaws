import PhotosUI
import SwiftUI

struct PostMediaField: View
{
    @ObservedObject var state: CreatePostState
    
    var body: some View
    {
        let isLoading = state.isLoadingMedia
        
        ScrollView(.horizontal, showsIndicators: false)
        {
            HStack(spacing: 12)
            {
                ForEach(state.media) { thumbnail($0) }
                
                if state.media.count < Constants.maxPostMedia
                {
                    PhotosPicker(selection: $state.pickerItems, maxSelectionCount: Constants.maxPostMedia - state.media.count, selectionBehavior: .ordered, matching: .any(of: [.images, .videos]))
                    {
                        VStack(spacing: 6)
                        {
                            if isLoading { ProgressView().tint(Colors.darkGreen) }
                            else
                            {
                                Image(.icnCamera).iconSize(29)
                                Text(.add).font(Fonts.Manrope.bold(13))
                            }
                        }
                        .foregroundStyle(Colors.darkGreen)
                        .frame(width: 112, height: 112)
                        .sketchCard(fill: Colors.leaf, seed: 9)
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .disabled(state.isLoadingMedia)
                }
            }
            .padding(.vertical, 4)
            .padding(.trailing, 4)
        }
        .scrollClipDisabled()
    }
    
    private func thumbnail(_ item: PostMedia) -> some View
    {
        Color.clear
            .overlay { Image(uiImage: item.preview).resizable().scaledToFill() }
            .frame(width: 112, height: 112)
            .clipShape(SketchShape(radius: 18, seed: 5))
            .overlay { SketchShape(radius: 18, seed: 5).stroke(Colors.darkGreen, lineWidth: 1.8) }
            .overlay(alignment: .bottomLeading)
            {
                if item.kind == .video
                {
                    Image(.icnVideo)
                        .iconSize(14)
                        .foregroundStyle(Colors.beis)
                        .frame(width: 34, height: 24)
                        .background(Colors.darkGreen, in: .capsule)
                        .padding(8)
                }
            }
            .overlay(alignment: .topTrailing)
            {
                Button { withAnimation { state.media.removeAll { $0.id == item.id } } } label:
                {
                    Image(.icnClose)
                        .iconSize(14)
                        .foregroundStyle(Colors.beis)
                        .frame(width: 26, height: 26)
                        .background(Colors.darkGreen, in: .circle)
                        .padding(6)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(item.kind == .video ? .removeVideo : .removePhoto)
            }
    }
}

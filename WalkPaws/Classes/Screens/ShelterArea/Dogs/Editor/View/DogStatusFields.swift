import PhotosUI
import SwiftUI

struct DogStatusFields: View
{
  @ObservedObject var state: DogEditorState
  
  var body: some View
  {
    VStack(alignment: .leading, spacing: 16)
    {
      FormField(title: .canItWalk) { ChipPicker(options: DogStatus.allCases, title: \.title, selection: $state.draft.status) }
      
      if state.draft.status != .available
      {
        FormField(title: .reason) { SketchTextArea(placeholder: .recoveringFromAnInjury, text: $state.draft.statusNote, limit: 200, lines: 1...4) }
      }
    }
  }
}


// MARK: - Preview
#Preview { PreviewBox { DogStatusFields(state: PreviewData.dogEditor) } }

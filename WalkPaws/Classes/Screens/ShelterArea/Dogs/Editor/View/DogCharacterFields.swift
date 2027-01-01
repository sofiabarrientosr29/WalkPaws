import PhotosUI
import SwiftUI

struct DogCharacterFields: View
{
  @ObservedObject var state: DogEditorState
  
  var body: some View
  {
    VStack(alignment: .leading, spacing: 16)
    {
      FormField(title: .personalitySeparatedByCommas) { SketchTextArea(placeholder: .affectionatePlayfulCalm, text: $state.draft.personality, limit: 160, lines: 1...3) }
      FormField(title: .itsStory) { SketchTextArea(placeholder: .describeDog, text: $state.draft.description, limit: 1000, lines: 4...10) }
      FormField(title: .walkingTips) { SketchTextArea(placeholder: .walkTipsExample, text: $state.draft.walkTips, limit: 500, lines: 2...6) }
    }
  }
}


// MARK: - Preview
#Preview { PreviewBox { DogCharacterFields(state: PreviewData.dogEditor) } }

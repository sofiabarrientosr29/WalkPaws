import PhotosUI
import SwiftUI

struct DogOperationFields: View
{
    @ObservedObject var state: DogEditorState
    
    var body: some View
    {
        VStack(alignment: .leading, spacing: 14)
        {
            Text(.operation).style(Styles.card).accessibilityAddTraits(.isHeader)
            
            if state.isOperationLocked
            {
                Text(.operationLockedInfo(state.draft.operationTitle, (state.dog?.operationRaised ?? 0).euros, (state.dog?.operationCost ?? 0).euros))
                    .style(Styles.text3)
            }
            else if state.isOperationClosed, state.draft.hasOperation, state.draft.operationTitle == state.dog?.operationTitle
            {
                Text(.operationInvoiced(state.draft.operationTitle))
                    .style(Styles.text3)
                
                Button(.closeAndStartAnother) { state.draft.hasOperation = false; state.draft.operationTitle = ""; state.draft.operationCost = "" }
                    .style(Styles.button)
                    .underline()
            }
            else
            {
                Toggle(isOn: $state.draft.hasOperation) { Text(.needsOperationMoney).style(Styles.fieldLabel) }
                    .tint(Colors.orange)
                
                if state.draft.hasOperation
                {
                    FormField(title: .whatDoesItNeed) { SketchTextArea(placeholder: .kneeOperation, text: $state.draft.operationTitle, limit: 60, lines: 1...2) }
                    
                    FormField(title: .costInEuros)
                    {
                        TextField("200", text: $state.draft.operationCost, prompt: Text(verbatim: "200").foregroundStyle(Colors.lightGreyGreen))
                            .keyboardType(.numberPad)
                            .style(Styles.number)
                            .tint(Colors.orange)
                            .padding(14)
                            .sketchCard(seed: 53)
                            .onChange(of: state.draft.operationCost) { state.draft.operationCost = String(state.draft.operationCost.filter { "0123456789".contains($0) }.prefix(5)) }
                    }
                    
                    Text(.operationHelp)
                        .style(Styles.note)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .sketchCard(fill: Colors.softOrange, seed: 41)
    }
}

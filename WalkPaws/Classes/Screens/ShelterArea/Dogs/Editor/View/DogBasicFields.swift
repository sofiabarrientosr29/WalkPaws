import PhotosUI
import SwiftUI

struct DogBasicFields: View
{
    @ObservedObject var state: DogEditorState
    
    var body: some View
    {
        VStack(alignment: .leading, spacing: 16)
        {
            FormField(title: .firstName) { AppTextField(placeholder: .firstName, icon: "icn_paw_darkGreen", text: $state.draft.name) }
            FormField(title: .breed) { AppTextField(placeholder: .mixedBreedLabrador, icon: "icn_paw_darkGreen", text: $state.draft.breed) }
            FormField(title: .sex) { ChipPicker(options: DogSex.allCases, title: \.title, selection: $state.draft.sex) }
            
            VStack(spacing: 10)
            {
                Toggle(isOn: $state.draft.knowsBirthDate) { Text(.knowBirthDate).style(Styles.fieldLabel) }
                    .tint(Colors.orange)
                
                if state.draft.knowsBirthDate
                {
                    DatePicker(.dateOfBirth, selection: $state.draft.birthDate, in: ...Date.now, displayedComponents: .date)
                        .style(Styles.body1)
                        .tint(Colors.orange)
                        .environment(\.locale, LanguageManager.shared.locale)
                        .environment(\.timeZone, .gmt)
                }
            }
            
            FormField(title: .size) { ChipPicker(options: DogSize.allCases, title: \.title, selection: $state.draft.size) }
            FormField(title: .energy) { ChipPicker(options: DogEnergy.allCases, title: \.title, selection: $state.draft.energy) }
            FormField(title: .coatColour) { ChipPicker(options: DogCoat.allCases, title: \.title, selection: $state.draft.coat) }
        }
    }
}

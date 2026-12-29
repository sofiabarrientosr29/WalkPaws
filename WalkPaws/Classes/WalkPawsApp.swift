import SwiftUI

@main
struct WalkPawsApp: App
{
    // MARK: - Body
    var body: some Scene
    {
        WindowGroup
        {
            RootView()
                .environment(\.locale, LanguageManager.shared.locale)
                .preferredColorScheme(.light)
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        }
    }
}

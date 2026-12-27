import SwiftUI

@main
struct WalkPawsApp: App
{
    @State private var session = AppSession()
    
    var body: some Scene
    {
        WindowGroup
        {
            RootView()
                .environment(session)
                .preferredColorScheme(.light)
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        }
    }
}

import Foundation
import Supabase

final class SupabaseManager
{
    static let shared = SupabaseManager()
    static let url = "https://oyrhazrswpfivdzbavkz.supabase.co"
    
    let client: SupabaseClient
    
    private init()
    {
        client = SupabaseClient(supabaseURL: URL(string: Self.url)!, supabaseKey: "sb_publishable_OZoEpqGCbBz3C0gDxA7_yg_KctQzPUQ",
            options: SupabaseClientOptions(
                auth: .init(emitLocalSessionAsInitialSession: true)
            )
        )
    }
}

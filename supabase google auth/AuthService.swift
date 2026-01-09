
import Foundation
import Supabase
import UIKit

final class AuthService: NSObject{
    //Singleton AuthService
    static let shared = AuthService()
    
    private let supabase: SupabaseClient
    //Create Supabase Client
    private override init(){
        // supabase URL, supabaseKey
        guard let supabaseURL = URL(string: "https://hvlojujxzkhtzevamyjd.supabase.co") else {
            fatalError("supabase URL invalid")
        }
        let supabaseKey = "sb_publishable_SE0sarn3fs021apBTROVIQ_IpmJdnTM"
        
        self.supabase = SupabaseClient(supabaseURL: supabaseURL, supabaseKey: supabaseKey)
        super.init()
    }
    
    //Check Login Users
    var currentUser: User?{
        get async{
            try? await supabase.auth.session.user
        }
    }
    
    // Check Login States
    var isAuthenticated: Bool{
        get async {
            (try? await supabase.auth.session.user) != nil
        }
    }
    
    // with Google Sign in
    func signInWithGoogle() async throws{

        //domain CallBack URL
        guard let redirectURL = URL(string: "oww.supabase-google-auth.auth://callback") else {
            throw NSError(domain: "AuthServiceError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid redirect URL"])
        }
        
        try await supabase.auth.signInWithOAuth(
            provider: Provider.google,
            redirectTo: redirectURL
        )
    }
    
    // Logout
    func signOut() async throws {
        try await supabase.auth.signOut()
    }
    
    //observe Stream State
    func observeAuthStateChanges() -> AsyncStream<(event: AuthChangeEvent, session: Session?)> {
        return supabase.auth.authStateChanges
    }
    
}

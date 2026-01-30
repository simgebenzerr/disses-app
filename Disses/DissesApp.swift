import SwiftUI
import FirebaseCore

// MARK: - Lifecycle Management
/// Handles system-level events and third-party SDK initializations.
class AppDelegate: NSObject, UIApplicationDelegate {
    
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        
        // Firebase Cloud Services Configuration
        FirebaseApp.configure()
        return true
    }
}

// MARK: - Application Root
@main
struct DissesApp: App {
    
    // MARK: - Adapter
    /// Integrates the legacy AppDelegate lifecycle with the modern SwiftUI App protocol.
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    var body: some Scene {
        WindowGroup {
            // Initial Entry Point: The root of the navigation stack
            LoginView()
        }
    }
}

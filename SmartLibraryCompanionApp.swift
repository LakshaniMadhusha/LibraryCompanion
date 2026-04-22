import SwiftUI

@main
struct SmartLibraryCompanionApp: App {
    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var appState = AppState()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authViewModel)
                .environmentObject(appState)
                .preferredColorScheme(.dark)
        }
    }
}

class AppState: ObservableObject {
    @Published var currentUser: User?
    @Published var isLibrarian: Bool = false
    @Published var selectedTab: Int = 0
}
